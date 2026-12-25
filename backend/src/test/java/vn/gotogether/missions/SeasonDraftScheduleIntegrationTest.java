package vn.gotogether.missions;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.dto.request.SaveScheduleRequest;
import vn.gotogether.missions.dto.request.SaveScheduleRequest.ScheduleChange;
import vn.gotogether.missions.dto.response.ScheduleGridResponse;
import vn.gotogether.missions.service.MissionLibraryService;
import vn.gotogether.missions.service.MissionScheduleService;
import vn.gotogether.seasons.domain.SeasonStatus;
import vn.gotogether.seasons.dto.request.SaveSeasonRequest;
import vn.gotogether.seasons.dto.response.AdminSeasonResponse;
import vn.gotogether.seasons.service.SeasonAdminService;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;

/** ADM-19 mùa Nháp và ADM-05 BR-03 bù nhiệm vụ cho tuần đang chạy. Rollback sau test. */
@SpringBootTest
@Transactional
@ExtendWith(OutputCaptureExtension.class)
class SeasonDraftScheduleIntegrationTest {

  @Autowired SeasonAdminService seasons;
  @Autowired MissionScheduleService schedule;
  @Autowired MissionLibraryService library;
  @Autowired JdbcTemplate jdbc;
  @Autowired Clock clock;
  @Autowired EntityManager entityManager;

  private final SeasonAdminService.Actor admin = new SeasonAdminService.Actor("1", "ADMIN", "::1");
  private final MissionLibraryService.Actor editor =
      new MissionLibraryService.Actor("1", "ADMIN", "::1");

  long cityId;
  long easy;
  long otherEasy;

  @BeforeEach
  void setUp() {
    cityId =
        jdbc.queryForObject(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-DRAFT', 'ZT Draft', 'ZT', now()) RETURNING id",
            Long.class);
    easy = mission("ZT-E1");
    otherEasy = mission("ZT-E2");
  }

  private long mission(String code) {
    return jdbc.queryForObject(
        "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty, status)"
            + " VALUES (?, ?, ?, 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
        Long.class,
        code,
        cityId,
        code);
  }

  /** Mùa Nháp bắt đầu từ 8 ngày trước: tuần 1 đã qua, tuần 2 đang chạy. */
  private SaveSeasonRequest body(int weeks) {
    return new SaveSeasonRequest(cityId, "ZT mùa", LocalDate.now(clock).minusDays(8), weeks, null);
  }

  /** ADM-19 AC-06: công bố bằng cách lưu mùa Nháp kèm publish. */
  private AdminSeasonResponse publish(long seasonId) {
    var s = seasons.list().stream().filter(x -> x.id() == seasonId).findFirst().orElseThrow();
    return seasons.update(
        seasonId, new SaveSeasonRequest(cityId, s.name(), s.startDate(), s.weeks(), true), admin);
  }

  private ScheduleGridResponse put(long seasonId, ScheduleGridResponse grid, int weekNo, Long id) {
    long weekId = grid.weeks().get(weekNo - 1).id();
    return schedule.save(
        new SaveScheduleRequest(seasonId, cityId, List.of(new ScheduleChange(weekId, "EASY", id))),
        editor);
  }

  @Test
  void muaMoiLaNhap_xepVaSuaThoaiMai_congBoThiChay(CapturedOutput output) {
    var season = seasons.create(body(6), admin);
    assertThat(season.status()).isEqualTo(SeasonStatus.DRAFT);

    var grid = schedule.grid(season.id(), cityId);
    assertThat(grid.weeks()).allMatch(w -> !w.locked() && !w.addOnly());
    grid = put(season.id(), grid, 1, easy);
    put(season.id(), grid, 6, otherEasy);
    // ADM-05 mục 12: schedule_save kèm số ô thay đổi
    assertThat(output).contains("event=schedule_save changes=1");

    // Rút còn 4 tuần: lịch tuần 6 bị bỏ, lịch tuần 1 giữ
    var shorter = seasons.update(season.id(), body(4), admin);
    assertThat(shorter.status()).isEqualTo(SeasonStatus.DRAFT);
    var after = schedule.grid(season.id(), cityId);
    assertThat(after.weeks()).hasSize(4);
    assertThat(after.weeks().get(0).slots().get(0).mission().id()).isEqualTo(easy);

    assertThat(publish(season.id()).status()).isEqualTo(SeasonStatus.RUNNING);
  }

  @Test
  void tuanDangChayChiThemVaoOTrong_tuanDaQuaChiXem() {
    var season = seasons.create(body(4), admin);
    publish(season.id());
    var grid = schedule.grid(season.id(), cityId);
    assertThat(grid.weeks().get(0).locked()).isTrue();
    assertThat(grid.weeks().get(1).addOnly()).isTrue();
    assertThat(grid.weeks().get(2).addOnly()).isFalse();

    assertThatThrownBy(() -> put(season.id(), grid, 1, easy)).isInstanceOf(BusinessException.class);
    var filled = put(season.id(), grid, 2, easy);
    assertThatThrownBy(() -> put(season.id(), filled, 2, otherEasy))
        .isInstanceOf(BusinessException.class);
    assertThatThrownBy(() -> put(season.id(), filled, 2, null))
        .isInstanceOf(BusinessException.class);
  }

  @Test
  void huyMuaNhap_conTrongDanhSachVaTraLaiKhoangThoiGian() {
    var future =
        new SaveSeasonRequest(cityId, "ZT sau", LocalDate.now(clock).plusDays(7), 4, false);
    var season = seasons.create(future, admin);
    put(season.id(), schedule.grid(season.id(), cityId), 1, easy);

    assertThat(seasons.cancel(season.id(), admin).status()).isEqualTo(SeasonStatus.CANCELLED);
    assertThat(seasons.list())
        .anyMatch(s -> s.id() == season.id() && s.status() == SeasonStatus.CANCELLED);
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM mission_schedule WHERE mission_id = ?", Integer.class, easy))
        .isZero();
    assertThatThrownBy(() -> seasons.cancel(season.id(), admin)).isInstanceOf(ApiException.class);
    // Cùng khoảng thời gian tạo được mùa khác; mùa Sắp diễn ra cũng hủy được
    var again = seasons.create(future, admin);
    publish(again.id());
    put(again.id(), schedule.grid(again.id(), cityId), 1, easy);
    assertThat(seasons.cancel(again.id(), admin).status()).isEqualTo(SeasonStatus.CANCELLED);
  }

  @Test
  void muaDangChayKhongHuyDuoc() {
    var season = seasons.create(body(4), admin);
    publish(season.id());
    assertThatThrownBy(() -> seasons.cancel(season.id(), admin)).isInstanceOf(ApiException.class);
  }

  @Test
  void chiXoaDuocNhiemVuChuaXepLich() {
    var season = seasons.create(body(4), admin);
    put(season.id(), schedule.grid(season.id(), cityId), 3, easy);

    assertThatThrownBy(() -> library.delete(easy, editor)).isInstanceOf(BusinessException.class);
    library.delete(otherEasy, editor);

    assertThat(
            jdbc.queryForObject(
                "SELECT deleted FROM mission WHERE id = ?", Boolean.class, otherEasy))
        .isTrue();
  }

  @Test
  void taoMuaChonCongBoNgayThiKhongQuaNhap() {
    var future =
        new SaveSeasonRequest(cityId, "ZT ngay", LocalDate.now(clock).plusDays(7), 4, true);
    assertThat(seasons.create(future, admin).status()).isEqualTo(SeasonStatus.UPCOMING);
  }

  @Test
  void suaMuaNhapVaCongBoTrongMotLan() {
    var draft = seasons.create(body(4), admin);
    var publish =
        new SaveSeasonRequest(cityId, "ZT đổi", LocalDate.now(clock).plusDays(7), 4, true);
    var published = seasons.update(draft.id(), publish, admin);
    assertThat(published.status()).isEqualTo(SeasonStatus.UPCOMING);
    assertThat(published.name()).isEqualTo("ZT đổi");
  }

  @Test
  void ketThucDuMotNgayThiAdminChotDuocVaMoPoster() {
    long old = publishedSeason("ZT cũ", LocalDate.now(clock).minusDays(60));
    // Kết thúc hôm qua: chưa đủ 1 ngày
    long justEnded = publishedSeason("ZT vừa xong", LocalDate.now(clock).minusDays(28));

    // QĐ-82: admin bấm “Chốt mùa”; mùa chưa đủ 1 ngày thì bị từ chối (V-03)
    seasons.finalizeSeason(old, admin);
    assertThatThrownBy(() -> seasons.finalizeSeason(justEnded, admin))
        .isInstanceOf(vn.gotogether.shared.error.BusinessException.class);

    var byId =
        seasons.list().stream()
            .collect(Collectors.toMap(AdminSeasonResponse::id, Function.identity()));
    assertThat(byId.get(old).status()).isEqualTo(SeasonStatus.ENDED);
    assertThat(byId.get(old).finalizedAt()).isNotNull();
    assertThat(byId.get(old).posterOpenedAt()).isNotNull();
    assertThat(byId.get(justEnded).status()).isEqualTo(SeasonStatus.ENDED);
    assertThat(byId.get(justEnded).finalizedAt()).isNull();
  }

  private long publishedSeason(String name, LocalDate start) {
    var request = new SaveSeasonRequest(cityId, name, start, 4, false);
    long id = seasons.create(request, admin).id();
    jdbc.update("UPDATE season SET published_at = now() WHERE id = ?", id);
    entityManager.clear();
    return id;
  }
}
