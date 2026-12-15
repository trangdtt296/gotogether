package vn.gotogether.checkins;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.gotogether.checkins.dto.request.CheckinRequest;
import vn.gotogether.checkins.dto.response.CheckinResponse;
import vn.gotogether.checkins.repository.CheckinRepository;
import vn.gotogether.checkins.repository.CheckinRepository.Target;
import vn.gotogether.checkins.service.CheckinService;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** APP-17: kiểm tra phía máy chủ khi check-in (V-02..V-10, BR-01..BR-08, BR-13). */
class CheckinServiceTest {

  static final Instant NOW = Instant.parse("2026-12-14T10:00:00Z");
  static final double LAT = 10.7769;
  static final double LNG = 106.7009;

  CheckinRepository repository = mock(CheckinRepository.class);
  CityApi cities = mock(CityApi.class);
  GroupApi groups = mock(GroupApi.class);
  SystemParameterApi parameters = mock(SystemParameterApi.class);
  Instant now = NOW;
  CheckinService service;

  @BeforeEach
  void setUp() {
    Clock clock =
        new Clock() {
          @Override
          public java.time.ZoneId getZone() {
            return ZoneOffset.UTC;
          }

          @Override
          public Clock withZone(java.time.ZoneId zone) {
            return this;
          }

          @Override
          public Instant instant() {
            return now;
          }
        };
    service = new CheckinService(repository, cities, groups, parameters, clock);
    when(parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION)).thenReturn(2);
    when(parameters.getInt(ParamKey.MISSION_CHECKIN_MAX_ACCURACY_M)).thenReturn(50);
    when(parameters.getInt(ParamKey.MISSION_CAPTURE_SECONDS)).thenReturn(120);
    when(parameters.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M)).thenReturn(100);
    when(groups.activeGroups(1L)).thenReturn(List.of(new ActiveGroup(7, "Nhóm", null, 3, 2)));
    target("SINGLE_POINT", 100, NOW.plusSeconds(86_400));
    when(repository.insertAttempt(
            anyLong(),
            anyLong(),
            anyLong(),
            anyLong(),
            any(),
            anyDouble(),
            anyDouble(),
            anyDouble(),
            any()))
        .thenReturn(99L);
  }

  void target(String type, Integer radius, Instant weekEnd) {
    when(repository.findTarget(anyLong(), any()))
        .thenReturn(
            Optional.of(
                new Target(5, 3, type, LAT, LNG, radius, NOW.minusSeconds(86_400), weekEnd)));
  }

  CheckinRequest at(double lat, double lng, double accuracy, Boolean mocked) {
    return new CheckinRequest(7L, lat, lng, accuracy, mocked);
  }

  MsgCode rejected(CheckinRequest req) {
    return ((BusinessException)
            org.junit.jupiter.api.Assertions.assertThrows(
                BusinessException.class, () -> service.checkin(1L, 10L, req)))
        .getMsgCode();
  }

  @Test
  void validCheckinOpensAttemptWithTwoMinuteWindow() {
    CheckinResponse r = service.checkin(1L, 10L, at(LAT, LNG, 12, false));
    assertThat(r.attemptId()).isEqualTo(99L);
    assertThat(r.submitDeadlineAt()).isEqualTo(NOW.plusSeconds(120));
  }

  @Test
  void AT_01_APP17_underTwoMinutesToWeekDeadlineIsRejectedWithMsg2112() {
    now = Instant.parse("2026-12-20T16:58:30Z"); // 23:58:30 giờ Việt Nam
    target("SINGLE_POINT", 100, Instant.parse("2026-12-20T16:59:59Z"));
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_12);
  }

  @Test
  void V03_APP17_outsideRadiusIsRejectedWithMsg2101() {
    assertThat(rejected(at(LAT + 0.005, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_01);
  }

  @Test
  void V03_APP17_freeMissionOutsideCityIsRejected() {
    target("CITY_FREE", null, NOW.plusSeconds(86_400));
    when(cities.containsPoint(3, LAT, LNG)).thenReturn(false);
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_01);
    when(cities.containsPoint(3, LAT, LNG)).thenReturn(true);
    assertThat(service.checkin(1L, 10L, at(LAT, LNG, 10, false)).distanceM()).isNull();
  }

  @Test
  void V02_APP17_accuracyWorseThan50mIsRejected() {
    assertThat(rejected(at(LAT, LNG, 80, false))).isEqualTo(MsgCode.MSG_17_02);
  }

  @Test
  void V04_APP17_mockedLocationIsRejectedWithMsg2103() {
    assertThat(rejected(at(LAT, LNG, 10, true))).isEqualTo(MsgCode.MSG_21_03);
  }

  @Test
  void V05_APP17_closedWeekIsRejectedWithMsg2105() {
    target("SINGLE_POINT", 100, NOW.minusSeconds(60));
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_05);
  }

  @Test
  void V06_APP17_groupAlreadyCompletedIsRejectedWithMsg2106() {
    when(repository.completion(5, 7))
        .thenReturn(
            Optional.of(
                new CheckinRepository.CompletionInfo(
                    "Hoàng Nam", Instant.parse("2026-12-15T02:30:00Z"))));
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_06);
  }

  @Test
  void V07_APP17_notAMemberIsRejectedWithMsg2107() {
    when(groups.activeGroups(1L)).thenReturn(List.of());
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_07);
  }

  @Test
  void V08_APP17_groupUnderTwoMembersIsRejectedWithMsg2110() {
    when(groups.activeGroups(1L)).thenReturn(List.of(new ActiveGroup(7, "Nhóm", null, 3, 1)));
    assertThat(rejected(at(LAT, LNG, 10, false))).isEqualTo(MsgCode.MSG_21_10);
  }
}
