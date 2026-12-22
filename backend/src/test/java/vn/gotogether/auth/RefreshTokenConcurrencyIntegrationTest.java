package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import vn.gotogether.auth.domain.DevicePlatform;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.support.CommittedTestData;

/**
 * Hai lần làm mới cùng một refresh token chạy đồng thời (APP-03 BR-09): chỉ một lần được đổi token,
 * lần còn lại nhận MSG-01-04. Không chạy trong {@code @Transactional} vì cần hai giao dịch thật.
 */
@SpringBootTest
class RefreshTokenConcurrencyIntegrationTest {

  @Autowired AppSessionService sessions;
  @Autowired JdbcTemplate jdbc;

  private final String prefix = "zth3" + ThreadLocalRandom.current().nextInt(100_000, 999_999);

  @AfterEach
  void cleanUp() {
    new CommittedTestData(jdbc).deleteByPrefix(prefix);
  }

  @Test
  void APP03_BR09_haiLanLamMoiDongThoi_chiMotLanThanhCong() throws Exception {
    long userId =
        jdbc.queryForObject(
            "INSERT INTO app_user (username, status) VALUES (?, 'ACTIVE') RETURNING id",
            Long.class,
            prefix);
    IssuedSession first =
        sessions.create(
            userId,
            LoginMethod.PASSWORD,
            new DeviceInfo("d-" + prefix, "Test", DevicePlatform.ANDROID, null));

    int callers = 2;
    CountDownLatch start = new CountDownLatch(1);
    List<Future<String>> results = new ArrayList<>();
    try (ExecutorService pool = Executors.newFixedThreadPool(callers)) {
      Callable<String> refresh =
          () -> {
            start.await();
            try {
              return sessions.refresh(first.refreshToken(), null).refreshToken();
            } catch (BusinessException e) {
              return e.getMsgCode().code();
            }
          };
      for (int i = 0; i < callers; i++) {
        results.add(pool.submit(refresh));
      }
      start.countDown();
      List<String> outcomes = new ArrayList<>();
      for (Future<String> f : results) {
        outcomes.add(f.get());
      }

      assertThat(outcomes).filteredOn(MsgCode.MSG_01_04.code()::equals).hasSize(1);
      String newToken =
          outcomes.stream()
              .filter(o -> !o.equals(MsgCode.MSG_01_04.code()))
              .findFirst()
              .orElseThrow();
      // Token mới của lần thành công vẫn dùng được
      assertThat(sessions.refresh(newToken, null).refreshToken()).isNotBlank();
    }
  }
}
