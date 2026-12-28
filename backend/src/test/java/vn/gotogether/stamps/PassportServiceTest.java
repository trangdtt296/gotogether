package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.stamps.dto.response.PassportResponse;
import vn.gotogether.stamps.dto.response.PassportResponse.WeekStatus;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.repository.StampRepository.ScheduledRow;
import vn.gotogether.stamps.repository.StampRepository.SeasonRow;
import vn.gotogether.stamps.repository.StampRepository.StampRow;
import vn.gotogether.stamps.repository.StampRepository.WeekRow;
import vn.gotogether.stamps.service.BadgeService;
import vn.gotogether.stamps.service.PassportService;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.UserProfile;

/** APP-22: trạng thái tuần, ô tem và ô mở nhiệm vụ. */
class PassportServiceTest {

  private static final Instant NOW = Instant.parse("2026-12-16T03:00:00Z");

  StampRepository repository = mock(StampRepository.class);
  UserAccountApi users = mock(UserAccountApi.class);
  CityApi cities = mock(CityApi.class);
  GroupApi groups = mock(GroupApi.class);
  SystemParameterApi params = mock(SystemParameterApi.class);
  PassportService service;

  @BeforeEach
  void setUp() {
    service =
        new PassportService(
            repository,
            users,
            cities,
            groups,
            mock(BadgeService.class),
            params,
            Clock.fixed(NOW, ZoneOffset.UTC));
    when(users.findProfile(1L))
        .thenReturn(Optional.of(new UserProfile("Minh Anh", 2L, null, true)));
    when(cities.list())
        .thenReturn(
            List.of(
                new CitySummary(1, "HN", "Hà Nội", "HN"),
                new CitySummary(2, "DN", "Đà Nẵng", "ĐN")));
    when(repository.seasons(1L, 2L, NOW)).thenReturn(List.of(new SeasonRow(5, "Mùa 1")));
    when(repository.runningSeason(2L, NOW)).thenReturn(Optional.of(5L));
    when(repository.weeks(5))
        .thenReturn(List.of(week(11, 1, -10), week(12, 2, -3), week(13, 3, 4)));
    when(repository.stamps(1L, 5))
        .thenReturn(
            List.of(new StampRow(11, "HARD", 30, "Biển Mỹ Khê", NOW.minusSeconds(600_000), null)));
    when(repository.scheduled(12))
        .thenReturn(List.of(new ScheduledRow(12, "EASY", 40), new ScheduledRow(12, "HARD", 41)));
    when(groups.activeGroups(1L)).thenReturn(List.of(new ActiveGroup(7, "Nhóm", null, 2, 3)));
  }

  /** Tuần bắt đầu cách {@code NOW} {@code days} ngày, dài 7 ngày. */
  private static WeekRow week(long id, int no, int days) {
    Instant start = NOW.plusSeconds(days * 86_400L);
    return new WeekRow(id, no, start, start.plusSeconds(7 * 86_400L - 1));
  }

  @Test
  void BR03_APP22_weeksAreNewestFirstWithStatusAndStamps() {
    PassportResponse p = service.passport(1L, null, null);

    assertThat(p.cityId()).isEqualTo(2);
    assertThat(p.weeks())
        .extracting(PassportResponse.PassportWeek::weekNo)
        .containsExactly(3, 2, 1);
    assertThat(p.weeks())
        .extracting(PassportResponse.PassportWeek::status)
        .containsExactly(WeekStatus.FUTURE, WeekStatus.CURRENT, WeekStatus.PAST);
    assertThat(p.currentWeekNo()).isEqualTo(2);
    assertThat(p.stampCount()).isEqualTo(1);
    assertThat(p.weeks().get(2).slots().get(2).stamp().missionId()).isEqualTo(30);
  }

  @Test
  void AC04_APP22_emptySlotOfCurrentWeekCarriesMissionWhenUserHasGroupInCity() {
    var current = service.passport(1L, null, null).weeks().get(1);
    assertThat(current.slots())
        .extracting(PassportResponse.PassportSlot::missionId)
        .containsExactly(40L, null, 41L);

    when(groups.activeGroups(1L)).thenReturn(List.of());
    PassportResponse noGroup = service.passport(1L, null, null);
    assertThat(noGroup.hasGroup()).isFalse();
    assertThat(noGroup.weeks().get(1).slots()).allMatch(s -> s.missionId() == null);
  }
}
