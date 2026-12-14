package vn.gotogether.seasons.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import net.javacrumbs.shedlock.spring.annotation.SchedulerLock;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.api.AdminDirectoryApi;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.seasons.domain.Season;
import vn.gotogether.seasons.repository.SeasonRepository;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * BR-04: quá 1 ngày chưa chốt bảng thì email nhắc Quản trị mỗi 6 giờ. Nội dung email chưa có trong
 * SRS (docs/ba-notes.md).
 */
@Slf4j
@Component
@RequiredArgsConstructor
class FinalizeReminderJob {

  private static final Duration GRACE = Duration.ofDays(1);
  private static final Duration INTERVAL = Duration.ofHours(6);

  private final SeasonRepository seasons;
  private final CityApi cities;
  private final AdminDirectoryApi admins;
  private final AppMailSender mailSender;
  private final Clock clock;

  @Scheduled(cron = "0 */15 * * * *")
  @SchedulerLock(name = "season-finalize-reminder")
  void remind() {
    Instant now = Instant.now(clock);
    seasons.findByDeletedFalseOrderByStartDateDesc().stream()
        .filter(s -> isDue(s, now) && cities.exists(s.getCityId()))
        .forEach(
            s -> {
              send(s);
              s.setFinalizeRemindedAt(now);
              seasons.save(s);
            });
  }

  private boolean isDue(Season s, Instant now) {
    // Mùa Nháp chưa từng chạy nên không có bảng để chốt
    return s.getPublishedAt() != null
        && s.getCancelledAt() == null
        && s.getFinalizedAt() == null
        && now.isAfter(s.endsAt(clock.getZone()).plus(GRACE))
        && (s.getFinalizeRemindedAt() == null
            || !now.isBefore(s.getFinalizeRemindedAt().plus(INTERVAL)));
  }

  private void send(Season season) {
    String name =
        season.getName()
            + cities.find(season.getCityId()).map(c -> " (" + c.name() + ")").orElse("");
    String subject = "GoTogether: chưa chốt bảng xếp hạng " + name;
    String body =
        """
        Xin chào,

        %s đã kết thúc hơn 1 ngày nhưng chưa chốt bảng xếp hạng. Hãy vào Web admin, mục Mùa chơi, \
        bấm "Chốt bảng xếp hạng".

        GoTogether
        """
            .formatted(name);
    for (String email : admins.activeAdministratorEmails()) {
      try {
        mailSender.send(email, subject, body);
      } catch (RuntimeException e) {
        // Không ghi địa chỉ email vào log
        log.warn("Không gửi được email nhắc chốt mùa: {}", e.getClass().getSimpleName());
      }
    }
  }
}
