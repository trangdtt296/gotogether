package vn.gotogether.missions;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.catchThrowableOfType;
import static org.mockito.Mockito.doReturn;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.dto.request.SaveScheduleRequest;
import vn.gotogether.missions.dto.request.SaveScheduleRequest.ScheduleChange;
import vn.gotogether.missions.dto.response.HomeResponse.MissionAreaStatus;
import vn.gotogether.missions.dto.response.ScheduleCandidateResponse;
import vn.gotogether.missions.dto.response.ScheduleGridResponse.Week;
import vn.gotogether.missions.service.HomeService;
import vn.gotogether.missions.service.MissionLibraryService;
import vn.gotogether.missions.service.MissionScheduleService;
import vn.gotogether.seasons.dto.request.SaveSeasonRequest;
import vn.gotogether.seasons.dto.response.AdminSeasonResponse;
import vn.gotogether.seasons.service.SeasonAdminService;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** AT phía máy chủ của ADM-05 trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
class MissionScheduleAcceptanceIntegrationTest {

  @Autowired SeasonAdminService seasons;
  @Autowired MissionScheduleService schedule;
  @Autowired HomeService home;
  @Autowired JdbcTemplate jdbc;

  /** Mặc định chạy giờ thật; AT-02 đổi giờ máy chủ. */
  @MockitoSpyBean Clock clock;

  private final SeasonAdminService.Actor admin = new SeasonAdminService.Actor("1", "ADMIN", "::1");
  private final MissionLibraryService.Actor editor =
      new MissionLibraryService.Actor("1", "ADMIN", "::1");

  long cityId;

  @BeforeEach
  void setUp() {
    cityId =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-SCHED', 'ZT Schedule', 'ZT', now()) RETURNING id");
  }

  @Test
  void AT_02_ADM05_sangTuan5_nhiemVuTuan5HienOTrangChu_oTuan5BiKhoa() {
    LocalDate start = LocalDate.now(clock).minusDays(1);
    long season = draftSeason("ZT mùa", start, 6);
    List<Long> week4 = fillWeek(season, 4);
    List<Long> week5 = fillWeek(season, 5);
    publish(season);
    long user =
        id(
            "INSERT INTO app_user (username, display_name, status)"
                + " VALUES ('zt_sched', 'ZT', 'ACTIVE') RETURNING id");
    Instant week5Start = start.plusDays(28).atStartOfDay(clock.getZone()).toInstant();

    // 23:59:59 ngày cuối tuần 4
    serverTime(week5Start.minusSeconds(1));
    assertThat(homeMissions(user)).containsExactlyElementsOf(week4);
    assertThat(week(season, 5).addOnly()).isFalse();

    // 00:00:00 ngày đầu tuần 5
    serverTime(week5Start);
    assertThat(homeMissions(user)).containsExactlyElementsOf(week5);
    assertThat(home.load(user, cityId, null, null).missionAreaStatus())
        .isEqualTo(MissionAreaStatus.READY);
    // BR-03: tuần đang chạy chỉ xếp thêm vào ô trống, ô đã có nhiệm vụ không đổi, không gỡ được
    assertThat(week(season, 5).addOnly()).isTrue();
    assertThat(rejected(season, 5, "EASY", mission("ZT-NEW", "EASY")).getMsgCode())
        .isEqualTo(MsgCode.MSG_A05_04);
    assertThat(rejected(season, 5, "EASY", null).getMsgCode()).isEqualTo(MsgCode.MSG_A05_04);
    assertThat(missionsOf(week(season, 5))).containsExactlyElementsOf(week5);
  }

  @Test
  void AT_03_ADM05_nhiemVuDaPhatHanhTuan2_xepVaoTuan7_traMsgA05_03() {
    // Tuần 1 đã qua, tuần 2 đang chạy
    long season = draftSeason("ZT mùa", LocalDate.now(clock).minusDays(8), 8);
    long x = mission("ZT-X", "EASY");
    put(season, 2, "EASY", x);
    publish(season);

    BusinessException error = rejected(season, 7, "EASY", x);

    assertThat(error.getMsgCode()).isEqualTo(MsgCode.MSG_A05_03);
    assertThat(error.getParams()).containsEntry("x", 2);
    assertThat(missionsOf(week(season, 7))).isEmpty();
    assertThat(missionsOf(week(season, 2))).containsExactly(x);
  }

  @Test
  void quyTacChung_ADM05_goKhongDauRaChuCoDau_goCoDauKhopDungDau() {
    long season = draftSeason("ZT mùa", LocalDate.now(clock).plusDays(7), 4);
    for (String title : List.of("Đi dạo", "Dừa xiêm")) {
      long id = mission("ZT-F" + title.length(), "EASY");
      jdbc.update("UPDATE mission SET title = ? WHERE id = ?", title, id);
    }
    assertThat(titles(season, "d")).containsExactlyInAnyOrder("Đi dạo", "Dừa xiêm");
    assertThat(titles(season, "đ")).containsExactly("Đi dạo");
    assertThat(titles(season, "DỪA")).containsExactly("Dừa xiêm");
    assertThat(titles(season, "dứa")).isEmpty();
  }

  private List<String> titles(long season, String keyword) {
    return schedule.candidates(season, cityId, keyword, null).stream()
        .map(ScheduleCandidateResponse::title)
        .toList();
  }

  @Test
  void AT_04_ADM05_nhiemVuDaXepMuaTruoc_khongHienTrongDanhSach_luuTraMsgA05_02() {
    long y = mission("ZT-Y", "EASY");
    long unused = mission("ZT-Z", "EASY");
    long previous = draftSeason("ZT mùa trước", LocalDate.now(clock).minusDays(60), 4);
    put(previous, 1, "EASY", y);
    // Mùa đã kết thúc thì không công bố qua service được
    jdbc.update("UPDATE season SET published_at = now() WHERE id = ?", previous);
    long season = draftSeason("ZT mùa này", LocalDate.now(clock).plusDays(7), 4);

    assertThat(schedule.candidates(season, cityId, null, null))
        .extracting(c -> c.id())
        .containsExactly(unused);
    assertThat(rejected(season, 1, "EASY", y).getMsgCode()).isEqualTo(MsgCode.MSG_A05_02);
    assertThat(missionsOf(week(season, 1))).isEmpty();
  }

  // ---------------------------------------------------------------- dữ liệu

  private void serverTime(Instant now) {
    doReturn(now).when(clock).instant();
  }

  private long draftSeason(String name, LocalDate start, int weeks) {
    return seasons.create(new SaveSeasonRequest(cityId, name, start, weeks, false), admin).id();
  }

  /** ADM-19 AC-06: công bố bằng cách lưu mùa Nháp kèm publish. */
  private AdminSeasonResponse publish(long seasonId) {
    var s = seasons.list().stream().filter(x -> x.id() == seasonId).findFirst().orElseThrow();
    return seasons.update(
        seasonId, new SaveSeasonRequest(cityId, s.name(), s.startDate(), s.weeks(), true), admin);
  }

  /** Xếp đủ 3 nhiệm vụ Dễ, Vừa, Khó cho một tuần. */
  private List<Long> fillWeek(long season, int weekNo) {
    List<Long> ids = new ArrayList<>();
    for (String slot : List.of("EASY", "MEDIUM", "HARD")) {
      long mission = mission("ZT-" + weekNo + slot.charAt(0), slot);
      put(season, weekNo, slot, mission);
      ids.add(mission);
    }
    return ids;
  }

  private long mission(String code, String difficulty) {
    return id(
        "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty, status)"
            + " VALUES (?, ?, ?, 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
        code,
        cityId,
        code,
        difficulty);
  }

  private void put(long season, int weekNo, String slot, Long mission) {
    var change = new ScheduleChange(week(season, weekNo).id(), slot, mission);
    schedule.save(new SaveScheduleRequest(season, cityId, List.of(change)), editor);
  }

  private BusinessException rejected(long season, int weekNo, String slot, Long mission) {
    return catchThrowableOfType(BusinessException.class, () -> put(season, weekNo, slot, mission));
  }

  private Week week(long season, int weekNo) {
    return schedule.grid(season, cityId).weeks().get(weekNo - 1);
  }

  private static List<Long> missionsOf(Week week) {
    return week.slots().stream()
        .filter(s -> s.mission() != null)
        .map(s -> s.mission().id())
        .toList();
  }

  private List<Long> homeMissions(long user) {
    return home.load(user, cityId, null, null).missions().stream().map(m -> m.id()).toList();
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
