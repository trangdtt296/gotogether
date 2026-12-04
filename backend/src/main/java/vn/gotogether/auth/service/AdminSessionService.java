package vn.gotogether.auth.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.dto.response.AdminMeResponse;
import vn.gotogether.auth.repository.AdminAccountRepository;
import vn.gotogether.auth.repository.AdminSessionRepository;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.ErrorCode;

/**
 * Phiên Web admin (ADM-01 BR-05): 8 giờ tính từ lúc đăng nhập hoặc 30 phút không thao tác. Hai mốc
 * lấy từ {@code app.admin-session.*} vì ADM-22 chưa có tham số này (docs/ba-notes.md). Phiên được
 * tạo khi đăng nhập ({@code AdminLoginService}).
 */
@Service
@RequiredArgsConstructor
public class AdminSessionService {

  /** Chỉ ghi lại lần thao tác cuối khi đã cũ hơn khoảng này, tránh ghi DB ở mọi request. */
  static final Duration TOUCH_INTERVAL = Duration.ofMinutes(1);

  private final AdminSessionRepository repository;
  private final AdminAccountRepository accounts;
  private final AppProperties props;
  private final Clock clock;

  /** Phiên còn hiệu lực thì ghi nhận một lần thao tác (gia hạn thời gian chờ). */
  @Transactional
  public boolean checkAndTouch(long sessionId) {
    Instant now = clock.instant();
    boolean active =
        repository
            .findById(sessionId)
            .map(s -> s.isActive(now, props.adminSession().idleTimeout()))
            .orElse(false);
    if (active) {
      repository.touch(sessionId, now, now.minus(TOUCH_INTERVAL));
    }
    return active;
  }

  /** Đăng xuất: hủy phiên hiện tại, token của phiên bị từ chối ngay. */
  @Transactional
  public void logout(long sessionId) {
    repository.revoke(sessionId, clock.instant());
  }

  /** Tài khoản của phiên đang đăng nhập (thanh trên, menu theo vai trò – BR-06). */
  @Transactional(readOnly = true)
  public AdminMeResponse currentAccount(long adminId) {
    AdminAccount a =
        accounts
            .findById(adminId)
            .filter(account -> !account.isDeleted())
            .orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND));
    return new AdminMeResponse(
        a.getId(), a.getEmail(), a.getFullName(), a.getRole(), a.getSponsorId());
  }

  /** Thời điểm hết hạn tuyệt đối của phiên tạo lúc {@code now} (dùng khi đăng nhập). */
  public Instant expiresAt(Instant now) {
    return now.plus(props.adminSession().absoluteTimeout());
  }
}
