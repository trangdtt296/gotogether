package vn.gotogether.missions;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.missions.dto.response.HomeCityListResponse;
import vn.gotogether.missions.dto.response.HomeCityListResponse.HomeCityOption;
import vn.gotogether.missions.dto.response.HomeResponse;
import vn.gotogether.missions.service.HomeService;

/** AT phía máy chủ của APP-08 Chọn thành phố trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
class AppCityListAcceptanceIntegrationTest {

  @Autowired HomeService home;
  @Autowired CityApi cities;
  @Autowired JdbcTemplate jdbc;

  long openCity;
  long closedCity;
  int sequence;

  @BeforeEach
  void setUp() {
    openCity = city("ZT-OPEN");
    closedCity = city("ZT-CLOSED");
    LocalDate start = LocalDate.now().minusDays(1);
    long season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT', ?, ?, now()) RETURNING id",
            openCity,
            start,
            start.plusDays(27));
    long week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at) VALUES (?, 1,"
                + " now() - interval '1 day', now() + interval '6 days') RETURNING id",
            season);
    for (String slot : List.of("EASY", "MEDIUM", "HARD")) {
      long mission =
          id(
              "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                  + " status) VALUES (?, ?, 'X', 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
              "ZT-8-" + ++sequence,
              openCity,
              slot);
      jdbc.update(
          "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
              + " VALUES (?, ?, ?, ?, ?)",
          season,
          week,
          openCity,
          slot,
          mission);
    }
  }

  @Test
  void AT01_APP08_danhSachTheoThuTuAdmin_moiDongCoSoNhiemVuTuanNay() {
    HomeCityListResponse result = home.cityOptions(null, null);

    // BR-01: đúng thứ tự admin đặt (thứ tự của danh mục thành phố)
    assertThat(result.cities().stream().map(HomeCityOption::id).toList())
        .isEqualTo(cities.list().stream().map(CityApi.CitySummary::id).toList());
    // BR-04: thành phố có mùa đang chạy với 3 nhiệm vụ
    assertThat(option(result, openCity).missionCount()).isEqualTo(3);
    assertThat(result.nearbyCityId()).isNull();
  }

  @Test
  void AT02_APP08_thanhPhoChuaMoMuaThiSoNhiemVuLaNull_appHienChuaMoMua() {
    HomeCityListResponse result = home.cityOptions(null, null);

    assertThat(option(result, closedCity).missionCount()).isNull();
  }

  @Test
  void AT12_APP08_thanhPhoMoiThemODanhMucHienNgayKhongCanCapNhatApp() {
    long fresh = city("ZT-NEW");

    assertThat(home.cityOptions(null, null).cities().stream().map(HomeCityOption::id))
        .contains(fresh);
  }

  @Test
  void AT04_APP08_chonThanhPhoCoNhomCuaToiThiNhomDangChonLaNhomO_thanhPhoDo() {
    long user = user("zt_a04");
    long group = groupIn(openCity, user);

    HomeResponse inOpen = home.load(user, openCity, null, null);
    HomeResponse inClosed = home.load(user, closedCity, null, null);

    assertThat(inOpen.selectedGroupId()).isEqualTo(group);
    assertThat(inClosed.selectedGroupId()).isNull();
    // BR-02: chỉ đổi thành phố đang xem, thành phố chính trong hồ sơ không đổi
    assertThat(inClosed.city().id()).isEqualTo(closedCity);
    assertThat(
            jdbc.queryForObject("SELECT main_city_id FROM app_user WHERE id = ?", Long.class, user))
        .isNull();
  }

  @Test
  void AT06_APP08_viTriTrongVungThanhPhoThiTraThanhPhoDangDung() {
    long hcm = cityOfProvince("79", "ZT HCM");
    // Trung tâm TP. Hồ Chí Minh
    HomeCityListResponse result = home.cityOptions(10.7769, 106.7009);

    assertThat(result.nearbyCityId()).isNotNull();
    assertThat(
            jdbc.queryForObject(
                "SELECT province_code FROM city WHERE id = ?", String.class, result.nearbyCityId()))
        .isEqualTo("79");
    assertThat(hcm).isPositive();
  }

  @Test
  void AT08_APP08_viTriNgoaiMoiThanhPhoThiKhongCoThanhPhoDangDung() {
    cityOfProvince("79", "ZT HCM");

    // Ngoài khơi vịnh Bắc Bộ, không thuộc tỉnh nào có thành phố
    assertThat(home.cityOptions(0.0, 0.0).nearbyCityId()).isNull();
  }

  @Test
  void AT18_APP39_coTuanSauThiTrangChuTraGioBatDauTuanSauDeAppDatNhac() {
    long user = user("zt_a18");
    long season =
        jdbc.queryForObject("SELECT id FROM season WHERE city_id = ?", Long.class, openCity);
    jdbc.update(
        "INSERT INTO season_week (season_id, week_no, start_at, end_at) VALUES (?, 2,"
            + " date_trunc('second', now()) + interval '6 days 1 second',"
            + " now() + interval '13 days')",
        season);

    HomeResponse result = home.load(user, openCity, null, null);

    // BR-03 (QĐ-82): tuần sau bắt đầu ngay sau hạn chót tuần này
    assertThat(result.nextWeekStartsAt()).isAfter(result.weekEndsAt());
    assertThat(result.nextWeekStartsAt())
        .isEqualTo(
            jdbc.queryForObject(
                    "SELECT start_at FROM season_week WHERE season_id = ? AND week_no = 2",
                    java.sql.Timestamp.class,
                    season)
                .toInstant());
  }

  @Test
  void AT21_APP39_tuanCuoiMuaChuaCoMuaSauThiKhongCoTuanSau_appKhongDatNhacTuanMoi() {
    long user = user("zt_a21");

    assertThat(home.load(user, openCity, null, null).nextWeekStartsAt()).isNull();
    assertThat(home.load(user, closedCity, null, null).nextWeekStartsAt()).isNull();
  }

  // ---------- Dữ liệu ----------

  private HomeCityOption option(HomeCityListResponse r, long cityId) {
    return r.cities().stream().filter(c -> c.id() == cityId).findFirst().orElseThrow();
  }

  private long city(String code) {
    return id(
        "INSERT INTO city (code, name, short_name, created_at) VALUES (?, ?, 'ZT', now())"
            + " RETURNING id",
        code,
        code);
  }

  /** Thành phố gán tỉnh [province]; đã có (dữ liệu dev) thì dùng lại vì mã tỉnh là duy nhất. */
  private long cityOfProvince(String province, String name) {
    List<Long> existing =
        jdbc.queryForList(
            "SELECT id FROM city WHERE province_code = ? AND NOT deleted", Long.class, province);
    if (!existing.isEmpty()) {
      return existing.getFirst();
    }
    return id(
        "INSERT INTO city (code, name, short_name, province_code, created_at)"
            + " VALUES (?, ?, 'ZT', ?, now()) RETURNING id",
        "ZT-P" + province,
        name,
        province);
  }

  private long user(String name) {
    return id("INSERT INTO app_user (username, status) VALUES (?, 'ACTIVE') RETURNING id", name);
  }

  private long groupIn(long city, long leader) {
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT nhóm', ?, ?) RETURNING id",
            city,
            "ZTH" + String.format("%03d", ++sequence),
            leader);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role) VALUES (?, ?, ?, 'LEADER')",
        group,
        leader,
        city);
    return group;
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
