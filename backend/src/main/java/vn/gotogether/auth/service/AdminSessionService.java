package vn.gotogether.auth.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.repository.AdminSessionRepository;
import vn.gotogether.shared.config.AppProperties;

/**
 * Phiên Web admin (ADM-01 BR-05): 8 giờ tính từ lúc đăng nhập hoặc 30 phút không thao tác. Hai mốc
 * lấy từ {@code app.admin-session.*} vì ADM-22 chưa có tham số này (docs/ba-notes.md). Tạo phiên
 * khi đăng nhập làm ở KAN-32.
 */
@Service
@RequiredArgsConstructor
public class AdminSessionService {

  /** Chỉ ghi lại lần thao tác cuối khi đã cũ hơn khoảng này, tránh ghi DB ở mọi request. */
  static final Duration TOUCH_INTERVAL = Duration.ofMinutes(1);

  private final AdminSessionRepository repository;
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

  /** Thời điểm hết hạn tuyệt đối của phiên tạo lúc {@code now} (dùng khi đăng nhập, KAN-32). */
  public Instant expiresAt(Instant now) {
    return now.plus(props.adminSession().absoluteTimeout());
  }
}
