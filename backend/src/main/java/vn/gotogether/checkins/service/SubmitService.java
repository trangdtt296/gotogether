package vn.gotogether.checkins.service;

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
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.checkins.dto.response.SubmitResponse;
import vn.gotogether.checkins.repository.CheckinRepository;
import vn.gotogether.checkins.repository.CheckinRepository.AttemptRow;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.storage.ImageFormat;
import vn.gotogether.stamps.api.StampApi;

/** Gửi ảnh kép để hoàn thành nhiệm vụ (APP-19). Máy chủ kiểm tra lại mọi điều kiện. */
@Service
@RequiredArgsConstructor
public class SubmitService {

  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final CheckinRepository repository;
  private final GroupApi groups;
  private final SystemParameterApi parameters;
  private final FileStorage storage;
  private final Clock clock;
  private final StampApi stamps;
  private final NotificationApi notifications;
  private final SecureRandom random = new SecureRandom();

  @Transactional
  public SubmitResponse submit(
      long userId, long attemptId, MultipartFile photo, Integer faceCount) {
    // APP-47 BR-05, BR-10: đang bảo trì thì lượt không được ghi nhận. Chặn trước khi chạm vào lượt
    // để lượt không bị đổi trạng thái hay tính lỗi; sau bảo trì người dùng check-in làm lại.
    if (parameters.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)) {
      throw new BusinessException(MsgCode.MSG_47_02, HttpStatus.SERVICE_UNAVAILABLE);
    }
    // BR-05: giờ máy chủ lúc bắt đầu nhận ảnh
    Instant now = Instant.now(clock);
    AttemptRow a =
        repository
            .lockAttempt(attemptId)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_21_04, HttpStatus.NOT_FOUND));
    // V-07: chỉ người check-in được gửi, và phải còn trong nhóm (BR-02)
    if (a.userId() != userId) {
      throw new BusinessException(MsgCode.MSG_21_07, HttpStatus.FORBIDDEN);
    }
    if ("COMPLETED".equals(a.status())) {
      throw repository
          .completion(a.scheduleId(), a.groupId())
          .map(info -> GroupAlreadyCompleted.of(info, clock))
          .orElseGet(() -> new BusinessException(MsgCode.MSG_21_06, HttpStatus.CONFLICT));
    }
    // V-01: trong thời lượng từ lúc check-in, cộng gia hạn tải ảnh
    long graceSeconds = parameters.getInt(ParamKey.MISSION_UPLOAD_GRACE_SECONDS);
    if (!"CHECKED_IN".equals(a.status())
        || now.isAfter(a.submitDeadlineAt().plusSeconds(graceSeconds))) {
      throw new BusinessException(MsgCode.MSG_21_04, HttpStatus.CONFLICT);
    }
    // V-02: nhiệm vụ còn hạn (hạn chót tuần cộng gia hạn, QĐ-50)
    if (now.isAfter(a.weekEndAt().plusSeconds(1 + graceSeconds))) {
      throw new BusinessException(MsgCode.MSG_21_05, HttpStatus.CONFLICT);
    }
    ActiveGroup group =
        groups.activeGroups(userId).stream()
            .filter(g -> g.id() == a.groupId())
            .findFirst()
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_21_07, HttpStatus.FORBIDDEN));
    // V-04
    if (group.memberCount() < parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION)) {
      throw new BusinessException(MsgCode.MSG_21_10, HttpStatus.CONFLICT);
    }
    // V-03, BR-08 của APP-17: lượt nhận trước thắng
    var taken = repository.completion(a.scheduleId(), a.groupId());
    if (taken.isPresent()) {
      throw GroupAlreadyCompleted.of(taken.get(), clock);
    }
    // V-05, BR-07 của APP-18: đủ số khuôn mặt tối thiểu (MVP máy chủ chưa đếm lại, QĐ-68)
    if (faceCount == null || faceCount < a.minFaces()) {
      throw new BusinessException(MsgCode.MSG_18_04, HttpStatus.UNPROCESSABLE_CONTENT)
          .param("số", a.minFaces());
    }
    if (photo == null || photo.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_19_04, HttpStatus.BAD_REQUEST);
    }
    ImageFormat format =
        ImageFormat.detect(photo)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_19_04, HttpStatus.BAD_REQUEST));

    String key = photoKey(now, format);
    try (InputStream in = photo.getInputStream()) {
      storage.save(key, in, photo.getSize(), format.contentType());
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    int points = parameters.getInt(points(a.difficulty()));
    var completionId = repository.insertCompletion(a, now, points, key, faceCount);
    if (completionId.isEmpty()) {
      // AT-01: hai thành viên gửi gần như cùng lúc, chỉ lượt vào trước được ghi nhận
      storage.delete(key);
      throw repository
          .completion(a.scheduleId(), a.groupId())
          .map(info -> GroupAlreadyCompleted.of(info, clock))
          .orElseGet(() -> new BusinessException(MsgCode.MSG_21_06, HttpStatus.CONFLICT));
    }
    // BR-02: danh sách người nhận tem chụp lại đúng lúc ghi nhận
    List<Long> members = groups.activeMemberIds(a.groupId());
    repository.insertParticipants(completionId.get(), members);
    // APP-22: tem vào hộ chiếu của mọi thành viên lúc ghi nhận
    stamps.award(
        new StampApi.Award(
            completionId.get(),
            a.missionId(),
            a.cityId(),
            a.seasonId(),
            a.seasonWeekId(),
            group.name(),
            now,
            members));
    repository.finishAttempt(a.id(), "COMPLETED", now);
    // MSG-19-01: mọi thành viên; bấm vào mở tem (APP-39 BR-01)
    var message =
        new Message(
            "MSG-19-01",
            Map.of(
                "Tên nhóm", group.name(),
                "tên nhiệm vụ", repository.missionTitle(a.missionId()),
                "điểm", String.valueOf(points)));
    for (Long member : members) {
      notifications.send(
          member, Category.GROUP_ACTIVITY, message, "/missions/" + a.missionId() + "/stamp");
    }
    return new SubmitResponse(completionId.get(), now, points, members.size());
  }

  private String photoKey(Instant now, ImageFormat format) {
    byte[] id = new byte[16];
    random.nextBytes(id);
    return "completion-photos/"
        + YearMonth.from(now.atZone(clock.getZone())).format(KEY_MONTH)
        + "/"
        + HexFormat.of().formatHex(id)
        + "."
        + format.extension();
  }

  private static ParamKey points(String difficulty) {
    return switch (difficulty) {
      case "EASY" -> ParamKey.MISSION_POINTS_EASY;
      case "MEDIUM" -> ParamKey.MISSION_POINTS_MEDIUM;
      default -> ParamKey.MISSION_POINTS_HARD;
    };
  }
}
