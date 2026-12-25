package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.dto.request.JoinGroupRequest;
import vn.gotogether.groups.dto.response.GroupPreviewResponse;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;
import vn.gotogether.groups.repository.JoinGroupRepository;
import vn.gotogether.groups.repository.JoinGroupRepository.CodeRow;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;

/** Xem trước nhóm theo mã mời và gửi yêu cầu tham gia (APP-14). */
@Service
@RequiredArgsConstructor
public class JoinGroupService {

  /** V-01: đủ 6 chữ cái hoặc số. */
  private static final Pattern CODE = Pattern.compile("[A-Z0-9]{6}");

  private final JoinGroupRepository requests;
  private final GroupWriteRepository groups;
  private final GroupSwitchService switching;
  private final JoinRequestExpiry expiry;
  private final CityApi cities;
  private final SystemParameterApi parameters;
  private final FileStorage storage;
  private final Clock clock;
  private final GroupNotifier notifier;

  /**
   * AC-02. Không chạy trong giao dịch: lần nhập sai phải được lưu lại dù yêu cầu trả lỗi (BR-07).
   */
  public GroupPreviewResponse preview(long userId, JoinGroupRequest req) {
    CodeRow group = lookup(userId, req);
    Membership current = membershipInCity(userId, group.cityId());
    boolean member = current != null && current.groupId() == group.id();
    if (!member) {
      checkRoom(group); // E6
    }
    return response(group, current, member);
  }

  /** AC-01: rời nhóm cũ nếu đã xác nhận (A4), tạo yêu cầu “Chờ duyệt” (BR-06). */
  @Transactional(noRollbackFor = {CodeRejected.class, Locked.class})
  public GroupPreviewResponse request(long userId, JoinGroupRequest req) {
    CodeRow group = lookup(userId, req);
    groups.lockGroup(group.id());
    Membership current = membershipInCity(userId, group.cityId());
    if (current != null && current.groupId() == group.id()) {
      return response(group, current, true); // A2: đã là thành viên thì không tạo yêu cầu
    }
    checkRoom(group); // V-06
    if (current != null
        && (req.leaveGroupId() == null || req.leaveGroupId() != current.groupId())) {
      // BR-03: chưa đồng ý rời đúng nhóm đang ở
      throw new BusinessException(MsgCode.MSG_14_07)
          .param("tên nhóm cũ", current.groupName())
          .param("Tên nhóm mới", group.name())
          .param("thành phố", cityName(group.cityId()));
    }
    Instant now = Instant.now(clock);
    switching.checkLimit(userId, group.cityId(), now); // BR-10
    if (current != null) {
      switching.leave(userId, current, req.successorId(), now);
    }
    expiry.expire(now); // yêu cầu quá hạn không chặn việc gửi lại
    if (!requests.hasPendingRequest(userId, group.id())) {
      requests.cancelPending(userId, group.cityId(), now); // BR-08
      try {
        requests.insertRequest(
            group.id(), userId, group.cityId(), requests.wasRemoved(userId, group.id()), now);
      } catch (DuplicateKeyException e) {
        // Bấm 2 lần hoặc 2 máy cùng gửi: chỉ mục duy nhất chặn yêu cầu thứ hai
        throw new ApiException(ErrorCode.CONFLICT, "Chưa gửi được yêu cầu. Bạn thử lại nhé.");
      }
      notifier.requested(group.id(), userId);
    }
    return response(group, null, false);
  }

  /** Mã sai phải được giữ lại dù giao dịch gửi yêu cầu kết thúc bằng lỗi. */
  private static final class CodeRejected extends BusinessException {
    private CodeRejected() {
      super(MsgCode.MSG_14_02);
    }
  }

  /** V-01, V-02, V-04, V-05. */
  private CodeRow lookup(long userId, JoinGroupRequest req) {
    String code = req.code() == null ? "" : req.code().replaceAll("\\s", "");
    code = code.toUpperCase(Locale.ROOT);
    String device = req.deviceId() == null || req.deviceId().length() > 100 ? null : req.deviceId();
    Instant now = Instant.now(clock);
    checkNotLocked(userId, device, now);
    CodeRow group = CODE.matcher(code).matches() ? requests.findByCode(code).orElse(null) : null;
    if (group == null) {
      requests.addFailure(userId, device, now);
      checkNotLocked(userId, device, now);
      throw new CodeRejected();
    }
    if (!group.active()) {
      throw new BusinessException(MsgCode.MSG_14_05);
    }
    return group;
  }

  /** BR-07: sai đủ số lần trong cửa sổ thì khóa từ lần sai cuối. */
  private void checkNotLocked(long userId, String device, Instant now) {
    int max = parameters.getInt(ParamKey.GROUP_CODE_MAX_ATTEMPTS);
    Duration lock = Duration.ofMinutes(parameters.getInt(ParamKey.GROUP_CODE_LOCK_MINUTES));
    List<Instant> failures = requests.recentFailures(userId, device, max);
    if (failures.size() < max) {
      return;
    }
    Instant latest = failures.getFirst();
    if (!failures.getLast().isBefore(latest.minus(lock)) && now.isBefore(latest.plus(lock))) {
      throw new Locked(lock.toMinutes());
    }
  }

  /** Khóa do thử sai (MSG-14-06); cũng phải giữ lại lần sai vừa ghi. */
  private static final class Locked extends BusinessException {
    private Locked(long minutes) {
      super(MsgCode.MSG_14_06, HttpStatus.TOO_MANY_REQUESTS);
      param("số phút", minutes);
    }
  }

  private Membership membershipInCity(long userId, long cityId) {
    return groups.activeMemberships(userId).stream()
        .filter(m -> m.cityId() == cityId)
        .findFirst()
        .orElse(null);
  }

  private void checkRoom(CodeRow group) {
    int max = parameters.getInt(ParamKey.GROUP_MAX_MEMBERS);
    if (group.memberCount() >= max) {
      throw new BusinessException(MsgCode.MSG_14_11)
          .param("tên nhóm", group.name())
          .param("số thành viên tối đa", max);
    }
  }

  private String cityName(long cityId) {
    return cities.find(cityId).map(CityApi.CitySummary::name).orElse("");
  }

  private GroupPreviewResponse response(CodeRow group, Membership current, boolean member) {
    return new GroupPreviewResponse(
        group.id(),
        group.name(),
        group.avatarKey() == null ? null : storage.publicUrl(group.avatarKey()).orElse(null),
        group.memberCount(),
        group.cityId(),
        cityName(group.cityId()),
        group.leaderName(),
        member,
        current == null || member
            ? null
            : new GroupPreviewResponse.CurrentGroup(current.groupId(), current.groupName()));
  }
}
