package vn.gotogether.settings.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.domain.SystemParameter;
import vn.gotogether.settings.repository.SystemParameterRepository;

class SystemParameterServiceTest {

  private final SystemParameterRepository repository = mock(SystemParameterRepository.class);
  private final MutableClock clock = new MutableClock(Instant.parse("2026-12-01T08:00:00Z"));
  private final List<SystemParameter> rows = new ArrayList<>();
  private SystemParameterService api;

  @BeforeEach
  void setUp() {
    when(repository.findAll()).thenAnswer(inv -> List.copyOf(rows));
    api = new SystemParameterService(repository, clock, Duration.ofSeconds(30));
  }

  private void row(ParamKey key, String value) {
    rows.removeIf(r -> r.getParamKey().equals(key.key()));
    SystemParameter p = new SystemParameter();
    p.setParamKey(key.key());
    p.setParamValue(value);
    p.setValueType(key.type());
    rows.add(p);
  }

  @Test
  void docGiaTriTuDatabase() {
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "150");
    row(ParamKey.APP_MAINTENANCE_ENABLED, "true");
    row(ParamKey.APP_IOS_MIN_VERSION, "1.2.0");
    row(ParamKey.APP_MAINTENANCE_END_AT, "2026-12-01T22:00:00+07:00");

    assertThat(api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).isEqualTo(150);
    assertThat(api.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)).isTrue();
    assertThat(api.getString(ParamKey.APP_IOS_MIN_VERSION)).isEqualTo("1.2.0");
    assertThat(api.getInstant(ParamKey.APP_MAINTENANCE_END_AT))
        .contains(Instant.parse("2026-12-01T15:00:00Z"));
  }

  @Test
  void thieuDongTrongDatabaseThiDungMacDinhSrs() {
    assertThat(api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).isEqualTo(100);
    assertThat(api.getInt(ParamKey.AUTH_OTP_TTL_MINUTES)).isEqualTo(5);
    assertThat(api.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)).isFalse();
  }

  @Test
  void giaTriHongThiDungMacDinhSrs() {
    row(ParamKey.GROUP_MAX_MEMBERS, "mười");
    row(ParamKey.APP_MAINTENANCE_ENABLED, "có");
    row(ParamKey.APP_MAINTENANCE_END_AT, "22h tối nay");

    assertThat(api.getInt(ParamKey.GROUP_MAX_MEMBERS)).isEqualTo(10);
    assertThat(api.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)).isFalse();
    assertThat(api.getInstant(ParamKey.APP_MAINTENANCE_END_AT)).isEmpty();
  }

  @Test
  void gioKetThucBaoTriTrongThiKhongCoGio() {
    row(ParamKey.APP_MAINTENANCE_END_AT, "");
    assertThat(api.getInstant(ParamKey.APP_MAINTENANCE_END_AT)).isEmpty();
  }

  @Test
  void cacheTrongThoiGianTtlKhongDocLaiDatabase() {
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "150");
    api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M);
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "200");
    clock.advance(Duration.ofSeconds(29));

    assertThat(api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).isEqualTo(150);
    verify(repository, times(1)).findAll();
  }

  @Test
  void hetTtlThiDocLaiDatabase() {
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "150");
    api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M);
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "200");
    clock.advance(Duration.ofSeconds(30));

    assertThat(api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).isEqualTo(200);
  }

  @Test
  void xoaCacheThiGiaTriMoiCoHieuLucNgay() {
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "150");
    api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M);
    row(ParamKey.MISSION_DEFAULT_RADIUS_M, "200");

    api.evictCache();

    assertThat(api.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).isEqualTo(200);
  }

  @Test
  void goiSaiHamDocChoKieuThamSoThiBaoLoiLapTrinh() {
    assertThatThrownBy(() -> api.getString(ParamKey.MISSION_DEFAULT_RADIUS_M))
        .isInstanceOf(IllegalArgumentException.class);
  }

  /** Đồng hồ chỉnh được để test thời gian cache. */
  static final class MutableClock extends Clock {
    private Instant now;

    MutableClock(Instant now) {
      this.now = now;
    }

    void advance(Duration d) {
      now = now.plus(d);
    }

    @Override
    public ZoneId getZone() {
      return ZoneId.of("UTC");
    }

    @Override
    public Clock withZone(ZoneId zone) {
      return this;
    }

    @Override
    public Instant instant() {
      return now;
    }
  }
}
