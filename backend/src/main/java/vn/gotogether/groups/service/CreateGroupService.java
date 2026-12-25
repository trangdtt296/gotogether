package vn.gotogether.groups.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.security.SecureRandom;
import java.time.Clock;
import java.time.Instant;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.domain.GroupNamePolicy;
import vn.gotogether.groups.dto.request.CreateGroupRequest;
import vn.gotogether.groups.dto.response.CreateGroupOptionsResponse;
import vn.gotogether.groups.dto.response.CreateGroupResponse;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;
import vn.gotogether.groups.repository.JoinGroupRepository;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.storage.ImageFormat;

/** Lập nhóm mới (APP-12). */
@Service
@RequiredArgsConstructor
public class CreateGroupService {

  /** BR-02, V-04: ảnh nhóm tối đa 10 MB. */
  private static final long MAX_AVATAR_BYTES = 10L * 1024 * 1024;

  static final Pattern AVATAR_KEY =
      Pattern.compile("group-avatars/\\d{4}/\\d{2}/[0-9a-f]{32}\\.(jpg|png|heic)");

  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  /** BR-04: chữ in hoa và số, bỏ O, 0, I, 1. */
  private static final String CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

  private static final int CODE_LENGTH = 6;

  private final GroupWriteRepository groups;
  private final CityApi cities;
  private final SystemParameterApi parameters;
  private final BannedWordApi bannedWords;
  private final FileStorage storage;
  private final GroupSwitchService switching;
  private final JoinGroupRepository requests;
  private final Clock clock;
  private final SecureRandom random = new SecureRandom();

  @Transactional(readOnly = true)
  public CreateGroupOptionsResponse options(long userId) {
    Map<Long, Membership> byCity =
        groups.activeMemberships(userId).stream()
            .collect(Collectors.toMap(Membership::cityId, Function.identity()));
    List<CityApi.CitySummary> all = cities.list();
    return new CreateGroupOptionsResponse(
        parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        all.stream()
            .filter(c -> !byCity.containsKey(c.id()))
            .map(c -> new CreateGroupOptionsResponse.FreeCity(c.id(), c.name()))
            .toList(),
        all.stream()
            .filter(c -> byCity.containsKey(c.id()))
            .map(
                c -> {
                  Membership m = byCity.get(c.id());
                  return new CreateGroupOptionsResponse.OccupiedCity(
                      c.id(), c.name(), m.groupId(), m.groupName());
                })
            .toList());
  }

  /** Tải ảnh nhóm (app đã cắt vuông, nén); ảnh chỉ gắn vào nhóm khi tạo nhóm (V-04). */
  public String uploadAvatar(MultipartFile file) {
    if (file == null || file.isEmpty() || file.getSize() > MAX_AVATAR_BYTES) {
      throw new BusinessException(MsgCode.MSG_12_06);
    }
    ImageFormat format =
        ImageFormat.detect(file).orElseThrow(() -> new BusinessException(MsgCode.MSG_12_06));
    byte[] id = new byte[16];
    random.nextBytes(id);
    String key =
        "group-avatars/"
            + YearMonth.now(clock).format(KEY_MONTH)
            + "/"
            + HexFormat.of().formatHex(id)
            + "."
            + format.extension();
    try (InputStream in = file.getInputStream()) {
      return storage.save(key, in, file.getSize(), format.contentType());
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  /** AC-03: kiểm tra, rời nhóm cũ nếu đã xác nhận (A2), tạo nhóm với người tạo là trưởng nhóm. */
  @Transactional
  public CreateGroupResponse create(long userId, CreateGroupRequest req) {
    String name = GroupNamePolicy.normalize(req.name());
    MsgCode nameError = GroupNamePolicy.check(name);
    if (nameError != null) {
      throw new BusinessException(nameError); // V-01, V-02
    }
    if (bannedWords.containsBannedWord(name)) {
      throw new BusinessException(MsgCode.MSG_12_03); // V-03
    }
    if (req.cityId() == null || !cities.exists(req.cityId())) {
      throw new BusinessException(MsgCode.MSG_12_10); // V-05
    }
    long cityId = req.cityId();
    String avatarKey = req.avatarKey();
    if (avatarKey != null && !AVATAR_KEY.matcher(avatarKey).matches()) {
      throw new ApiException(ErrorCode.VALIDATION, "Ảnh nhóm không hợp lệ.");
    }

    Membership current =
        groups.activeMemberships(userId).stream()
            .filter(m -> m.cityId() == cityId)
            .findFirst()
            .orElse(null);
    // BR-03, BR-07: mỗi thành phố 1 nhóm, trừ khi đã đồng ý rời đúng nhóm đó (MSG-12-09)
    if (current != null
        && (req.leaveGroupId() == null || req.leaveGroupId() != current.groupId())) {
      throw new BusinessException(MsgCode.MSG_12_10);
    }
    Instant now = Instant.now(clock);
    switching.checkLimit(userId, cityId, now);
    if (current != null) {
      switching.leave(userId, current, null, now);
    }

    // APP-14 BR-08: đã có nhóm ở thành phố này thì yêu cầu đang chờ không còn ý nghĩa
    requests.cancelPending(userId, cityId, now);

    String code = newInviteCode();
    long groupId;
    try {
      groupId = groups.insertGroup(cityId, name, avatarKey, code, userId);
      groups.insertLeader(groupId, userId, cityId, now);
    } catch (DuplicateKeyException e) {
      // Bấm 2 lần hoặc 2 máy cùng tạo: chỉ mục duy nhất chặn nhóm thứ hai
      throw new ApiException(ErrorCode.CONFLICT, "Chưa tạo được nhóm. Bạn thử lại nhé.");
    }
    return new CreateGroupResponse(groupId, name, cityId, code);
  }

  private String newInviteCode() {
    while (true) {
      StringBuilder code = new StringBuilder(CODE_LENGTH);
      for (int i = 0; i < CODE_LENGTH; i++) {
        code.append(CODE_ALPHABET.charAt(random.nextInt(CODE_ALPHABET.length())));
      }
      if (!groups.inviteCodeExists(code.toString())) {
        return code.toString();
      }
    }
  }
}
