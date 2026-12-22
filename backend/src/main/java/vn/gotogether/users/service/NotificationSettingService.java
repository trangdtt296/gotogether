package vn.gotogether.users.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.domain.UserNotificationSetting;
import vn.gotogether.users.dto.request.NotificationSettingsRequest;
import vn.gotogether.users.dto.response.NotificationSettingsResponse;
import vn.gotogether.users.repository.AppUserRepository;
import vn.gotogether.users.repository.UserNotificationSettingRepository;

/** Công tắc thông báo ở APP-42 (AC-01, BR-01): đọc và lưu ngay khi gạt. */
@Service
@RequiredArgsConstructor
public class NotificationSettingService {

  private final UserNotificationSettingRepository settings;
  private final AppUserRepository users;
  private final Clock clock;

  /** BR-01: chưa từng lưu thì bật hết. */
  @Transactional(readOnly = true)
  public NotificationSettingsResponse get(long userId) {
    requireActive(userId);
    return toResponse(settings.findById(userId).orElseGet(() -> defaults(userId)));
  }

  /** AC-01: lưu ngay trạng thái đủ 4 công tắc app gửi lên. */
  @Transactional
  public NotificationSettingsResponse update(long userId, NotificationSettingsRequest req) {
    requireActive(userId);
    UserNotificationSetting s = settings.findById(userId).orElseGet(() -> defaults(userId));
    s.setNewMissionEnabled(req.newMission());
    s.setGroupActivityEnabled(req.groupActivity());
    s.setProposalBadgeVoucherEnabled(req.proposalBadgeVoucher());
    s.setEventTicketEnabled(req.eventTicket());
    s.setUpdatedAt(Instant.now(clock));
    return toResponse(settings.save(s));
  }

  private void requireActive(long userId) {
    users
        .findById(userId)
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
  }

  private static UserNotificationSetting defaults(long userId) {
    UserNotificationSetting s = new UserNotificationSetting();
    s.setUserId(userId);
    return s;
  }

  private static NotificationSettingsResponse toResponse(UserNotificationSetting s) {
    return new NotificationSettingsResponse(
        s.isNewMissionEnabled(),
        s.isGroupActivityEnabled(),
        s.isProposalBadgeVoucherEnabled(),
        s.isEventTicketEnabled());
  }
}
