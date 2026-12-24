package vn.gotogether.checkins.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.checkins.api.CompletionModerationApi;
import vn.gotogether.checkins.repository.CompletionModerationRepository;
import vn.gotogether.checkins.repository.CompletionModerationRepository.CompletionRow;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.stamps.api.StampApi;

/** Ẩn ảnh, hủy lượt hoàn thành theo quyết định của admin (ADM-15 A1, A2). */
@Service
@RequiredArgsConstructor
public class CompletionModerationService implements CompletionModerationApi {

  private final CompletionModerationRepository repository;
  private final StampApi stamps;
  private final NotificationApi notifications;
  private final Clock clock;

  @Override
  @Transactional
  public void hidePhoto(long completionId) {
    if (!repository.hidePhoto(completionId)) {
      throw new ApiException(ErrorCode.CONFLICT, "Ảnh của lượt này đã được ẩn.");
    }
  }

  // Điểm và hạng tính từ các lượt VALID nên đổi trạng thái là đủ để trừ điểm (APP-27)
  @Override
  @Transactional
  public void cancel(long completionId, String adminId, String reason) {
    CompletionRow c =
        repository
            .lock(completionId)
            .orElseThrow(() -> new NotFoundException("Lượt hoàn thành không còn."));
    if (!"VALID".equals(c.status())) {
      throw new ApiException(ErrorCode.CONFLICT, "Lượt này đã bị hủy trước đó.");
    }
    // ADM-15 BR-06, APP-27 BR-09: kết quả mùa đã chốt là cuối cùng
    if (c.seasonFinalized()) {
      throw new BusinessException(MsgCode.MSG_A15_05, HttpStatus.CONFLICT);
    }
    repository.cancel(completionId, adminId, reason, Instant.now(clock));
    // APP-22 BR-08; APP-39 BR-05: luôn gửi, bấm mở hộ chiếu của thành phố đó
    Message message = new Message("MSG-39-12", Map.of("tên nhiệm vụ", c.missionTitle()));
    for (long userId : stamps.revoke(completionId)) {
      notifications.send(userId, Category.ALWAYS, message, "/cities/" + c.cityId() + "/passport");
    }
  }
}
