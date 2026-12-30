package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.auth.service.admin.AdminAccountService;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.AdminRole;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-19, 22, 23, 25 qua API thật (có kiểm tra quyền theo vai
 * trò). Rollback sau test; bộ nhớ đệm tham số được bỏ lại ở {@link #cleanUp()}.
 */
@SpringBootTest
@Transactional
class AdminAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired AdminAccountService accountService;
  @Autowired SystemParameterApi params;
  @Autowired org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;

  MockMvc mvc;
  long adminId;
  String token;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    adminId = createAdmin("zt-adm-main@test.invalid", AdminRole.ADMIN);
    token = tokenOf(adminId, AdminRole.ADMIN);
  }

  @AfterEach
  void cleanUp() {
    params.evictCache();
  }

  // ---------- ADM-19 Mùa ----------

  @Test
  void AT01_ADM19_muaBatDauThuHai07092026_12Tuan_ketThucChuNhat29112026() throws Exception {
    long city = city("ZT-S1");
    createSeason(city, "ZT Mùa 1", "2026-09-07", 12)
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.startDate").value("2026-09-07"))
        .andExpect(jsonPath("$.endDate").value("2026-11-29"))
        .andExpect(jsonPath("$.weeks").value(12));
    assertThat(
            LocalDate.parse("2026-11-29").toEpochDay()
                - LocalDate.parse("2026-09-07").toEpochDay()
                + 1)
        .isEqualTo(84);
  }

  @Test
  void AT02_ADM19_mua2BatDauKhiMua1CungThanhPhoChuaKetThucThiBaoMSGA1901() throws Exception {
    long city = city("ZT-S2");
    createSeason(city, "ZT Mùa 1", "2026-09-07", 12).andExpect(status().isCreated());

    // Bắt đầu giữa mùa 1 và trùm đúng ngày cuối mùa 1: bị từ chối
    createSeason(city, "ZT Mùa 2", "2026-11-23", 12)
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A19-01"));
    createSeason(city, "ZT Mùa 2", "2026-11-29", 12)
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A19-01"));
    // QĐ-77: được sát nhau, mùa 2 bắt đầu ngay sau ngày cuối mùa 1
    createSeason(city, "ZT Mùa 2", "2026-11-30", 12).andExpect(status().isCreated());
  }

  @Test
  void AT02_ADM19_thanhPhoKhacNhauKhongBiTinhChongLan() throws Exception {
    createSeason(city("ZT-S3A"), "ZT A", "2026-09-07", 12).andExpect(status().isCreated());
    createSeason(city("ZT-S3B"), "ZT B", "2026-09-07", 12).andExpect(status().isCreated());
  }

  @Test
  void AT04_ADM19_muaKetThucDu1NgayCoNutChotMua_muaVuaKetThucThiChua() throws Exception {
    long city = city("ZT-S4");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    // Kết thúc 3 ngày trước: đã đủ 1 ngày; kết thúc hôm qua: chưa đủ 1 ngày (BR-07)
    long old = publishedSeason(city, "ZT cũ", today.minusDays(3 + 27), today.minusDays(3));
    long recent = publishedSeason(city, "ZT mới", today.minusDays(1 + 27), today.minusDays(1));

    mvc.perform(get("/admin/seasons").header("Authorization", bearer()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$[?(@.id == %d)].finalizable".formatted(old)).value(true))
        .andExpect(jsonPath("$[?(@.id == %d)].finalizable".formatted(recent)).value(false));
    // QĐ-82: không có tác vụ tự chốt, chưa bấm thì chưa chốt
    assertThat(finalizedAt(old)).isNull();
  }

  @Test
  void AT05_ADM19_bamChotMuaThiCoDinhBangMoPosterGhiNhatKyTenAdmin() throws Exception {
    long city = city("ZT-S5");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    long season = publishedSeason(city, "ZT chốt", today.minusDays(3 + 27), today.minusDays(3));

    mvc.perform(post("/admin/seasons/{id}/finalize", season).header("Authorization", bearer()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.finalizable").value(false))
        .andExpect(jsonPath("$.finalizedAt").isNotEmpty());

    assertThat(finalizedAt(season)).isNotNull();
    assertThat(
            jdbc.queryForObject(
                "SELECT poster_opened_at FROM season WHERE id = ?", Timestamp.class, season))
        .isNotNull();
    // BR-03: người thực hiện là admin đã bấm
    assertThat(
            jdbc.queryForList(
                "SELECT actor_id FROM admin_audit_log WHERE target_type = 'SEASON'"
                    + " AND target_id = ? AND action IN ('SEASON_FINALIZE', 'SEASON_POSTER_OPEN')",
                String.class,
                String.valueOf(season)))
        .hasSize(2)
        .containsOnly(String.valueOf(adminId));
  }

  @Test
  void AT06_ADM19_goiThangApiChotMuaChuaDu1NgayHoacDaChotThiMSGA1917() throws Exception {
    long city = city("ZT-S6");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    long recent = publishedSeason(city, "ZT mới", today.minusDays(1 + 27), today.minusDays(1));
    long old = publishedSeason(city("ZT-S6B"), "ZT cũ", today.minusDays(30), today.minusDays(3));

    mvc.perform(post("/admin/seasons/{id}/finalize", recent).header("Authorization", bearer()))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A19-17"));
    assertThat(finalizedAt(recent)).isNull();

    mvc.perform(post("/admin/seasons/{id}/finalize", old).header("Authorization", bearer()))
        .andExpect(status().isOk());
    Timestamp first = finalizedAt(old);
    mvc.perform(post("/admin/seasons/{id}/finalize", old).header("Authorization", bearer()))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A19-17"));
    assertThat(finalizedAt(old)).isEqualTo(first);
  }

  @Test
  void AT07_ADM19_ketThuc3NgayChuaChotThiAPP27VanDangChotKetQua() {
    long city = city("ZT-S7");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    long season = publishedSeason(city, "ZT chờ", today.minusDays(3 + 27), today.minusDays(3));
    long user =
        jdbc.queryForObject(
            "INSERT INTO app_user (username, display_name, status) VALUES ('zt_s7', 'ZT', 'ACTIVE')"
                + " RETURNING id",
            Long.class);

    var board = leaderboard.leaderboard(user, city, season);

    // BR-07 của ADM-19, BR-09 của APP-27: MSG-27-02 tới khi admin chốt
    assertThat(board.settling()).isTrue();
  }

  @Autowired vn.gotogether.leaderboard.service.LeaderboardService leaderboard;

  private Timestamp finalizedAt(long season) {
    return jdbc.queryForObject(
        "SELECT finalized_at FROM season WHERE id = ?", Timestamp.class, season);
  }

  // ADM-19 AT-03 (hủy lượt của mùa đã chốt): ModerationReviewAcceptanceIntegrationTest

  // ---------- ADM-22 Tham số ----------

  @Test
  void AT02_ADM22_banKinhMacDinh600BiTuChoiMSGA2202_khoang30Den500() throws Exception {
    saveParam("mission.default_radius_m", "600")
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A22-02"));
    assertThat(paramValue("mission.default_radius_m")).isNotEqualTo("600");
    saveParam("mission.default_radius_m", "500").andExpect(status().isOk());
    saveParam("mission.default_radius_m", "29")
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A22-02"));
  }

  @Test
  void AT01_ADM22_doiSoLanSaiToiDa5Thanh3_APP03KhoaTamSau3LanSai() throws Exception {
    String username = "zt_adm22_" + System.nanoTime() % 1_000_000;
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, password_hash, status)"
            + " VALUES (?, ?, ?, ?, 'ACTIVE')",
        username,
        username + "@example.com",
        username + "@example.com",
        passwordEncoder.encode(PASSWORD));
    assertThat(paramValue("auth.password.max_failures")).isEqualTo("5");

    saveParams(java.util.Map.of("auth.password.max_failures", "3", "auth.password.warn_from", "2"))
        .andExpect(status().isOk());
    params.evictCache(); // trong test chưa commit nên bỏ cache thủ công như sau commit thật

    String device = "{\"deviceId\":\"zt-adm22\",\"deviceName\":\"Pixel\",\"platform\":\"ANDROID\"}";
    appLogin(username, "Sai@Matkhau1", device).andExpect(jsonPath("$.code").value("MSG-03-03"));
    appLogin(username, "Sai@Matkhau1", device).andExpect(jsonPath("$.code").value("MSG-03-05"));
    // Lần sai thứ 3 khóa tạm, thông báo nêu "3 lần"
    appLogin(username, "Sai@Matkhau1", device)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-03-04"))
        .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.containsString("3 lần")));
    // Đúng mật khẩu trong lúc khóa vẫn bị chặn
    appLogin(username, PASSWORD, device).andExpect(jsonPath("$.code").value("MSG-03-04"));
  }

  @Test
  void AT05_ADM22_khoaSau3LanMaLan9MoiBao_MSGA2211_khongLuuGi() throws Exception {
    saveParams(java.util.Map.of("auth.password.max_failures", "3", "auth.password.warn_from", "9"))
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A22-11"))
        .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.endsWith("(3).")))
        .andExpect(
            jsonPath("$.detail")
                .value(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("MSG-03"))));
  }

  @Test
  void BR08_ADM22_nguongBaoBangSoLanKhoaCungBiTuChoi() throws Exception {
    saveParam("auth.password.warn_from", paramValue("auth.password.max_failures"))
        .andExpect(jsonPath("$.code").value("MSG-A22-11"));
  }

  @org.junit.jupiter.params.ParameterizedTest
  @org.junit.jupiter.params.provider.CsvSource({
    "mission.points.easy, 4, mission.points.medium, 2",
    "mission.points.hard, 1, mission.points.medium, 2",
    "auth.device.max_failures, 50, auth.ip.max_failures, 20",
    "auth.unattested.max_failures, 10, auth.device.max_failures, 8",
    "auth.otp.device_send_limit, 50, auth.otp.ip_send_limit, 20",
    "group.max_members, 2, group.min_members_for_mission, 3",
    "mission.min_faces, 3, group.min_members_for_mission, 2"
  })
  void AT06_ADM22_thamSoLienQuanKhongKhop_MSGA2208(
      String key, String value, String other, String otherValue) throws Exception {
    setParam(other, otherValue);
    saveParam(key, value)
        .andExpect(status().isUnprocessableContent())
        .andExpect(jsonPath("$.code").value("MSG-A22-08"));
  }

  @Test
  void BR08_ADM22_giaTriCuDangLech_vanLuuDuocThamSoKhac() throws Exception {
    setParam("auth.password.warn_from", "9");
    saveParam("mission.default_radius_m", "120").andExpect(status().isOk());
  }

  private void setParam(String key, String value) {
    jdbc.update("UPDATE system_parameter SET param_value = ? WHERE param_key = ?", value, key);
  }

  // ---------- ADM-23 Tài khoản quản trị ----------

  @Test
  void AT02_ADM23_chiConMot_QuanTriThiKhongKhoaHayHaVaiTroDuoc_MSGA2303() {
    onlyAdministrator();
    // Hai Quản trị khóa lẫn nhau cùng lúc: người gọi vừa bị khóa, không còn Quản trị nào khác
    var actor = new AdminAccountService.Actor("0", "ADMIN", "127.0.0.1");

    for (org.assertj.core.api.ThrowableAssert.ThrowingCallable action :
        java.util.List.<org.assertj.core.api.ThrowableAssert.ThrowingCallable>of(
            () -> accountService.lock(adminId, actor),
            () -> accountService.changeRole(adminId, AdminRole.CONTENT, actor))) {
      assertThatThrownBy(action)
          .isInstanceOfSatisfying(
              BusinessException.class,
              e -> assertThat(e.getMsgCode()).isEqualTo(MsgCode.MSG_A23_03));
    }
    assertThat(statusOf(adminId)).isEqualTo("ACTIVE");
  }

  @Test
  void AT03_ADM23_khongKhoaDoiVaiTroXoaDuocChinhMinh_MSGA2304() throws Exception {
    createAdmin("zt-adm-other@test.invalid", AdminRole.ADMIN);

    for (var request :
        java.util.List.of(
            post("/admin/accounts/{id}/lock", adminId),
            put("/admin/accounts/{id}/role", adminId)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"role\":\"CONTENT\"}"),
            delete("/admin/accounts/{id}", adminId))) {
      mvc.perform(request.header("Authorization", bearer()))
          .andExpect(status().isConflict())
          .andExpect(jsonPath("$.code").value("MSG-A23-04"));
    }
    assertThat(statusOf(adminId)).isEqualTo("ACTIVE");
  }

  @Test
  void ADM23_taiKhoanDaKichHoatChiKhoa_khongXoaDuoc() throws Exception {
    long other = createAdmin("zt-adm-other@test.invalid", AdminRole.ADMIN);

    mvc.perform(delete("/admin/accounts/{id}", other).header("Authorization", bearer()))
        .andExpect(status().isConflict());
    assertThat(statusOf(other)).isEqualTo("ACTIVE");
  }

  @Test
  void AT02_ADM23_conQuanTriKhacThiKhoaDuoc() throws Exception {
    onlyAdministrator();
    long other = createAdmin("zt-adm-other@test.invalid", AdminRole.ADMIN);

    mvc.perform(post("/admin/accounts/{id}/lock", other).header("Authorization", bearer()))
        .andExpect(status().isOk());
    assertThat(statusOf(other)).isEqualTo("LOCKED");
  }

  @Disabled(
      "ADM-23 AT-01: MSG-A23-02 (Nhân viên quán chưa chọn nhà tài trợ) chưa được ném ở đâu: MVP chưa"
          + " làm nhà tài trợ (quyết định 04/12/2026), máy chủ chỉ nhận Quản trị, Nội dung, Kiểm"
          + " duyệt và trả 400 cho vai trò khác. Bật lại khi làm ADM-08..10.")
  @Test
  void AT01_ADM23_nhanVienQuanKhongChonNhaTaiTroThiBaoMSGA2302() {}

  @Test
  void ADM23_vaiTroNhanVienQuanChuaDuocHoTroOMVP_400() throws Exception {
    mvc.perform(
            post("/admin/accounts")
                .header("Authorization", bearer())
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"email\":\"zt-shop@test.invalid\",\"fullName\":\"Quán\",\"role\":\"SHOP_STAFF\"}"))
        .andExpect(status().isBadRequest());
  }

  // ---------- ADM-25 Nhật ký ----------

  @Test
  void AT01_ADM25_doiThamSo5Thanh3ThiNhatKyCoDongGhiTaiKhoanIPVaGiaTriCuMoi() throws Exception {
    setParam("auth.password.warn_from", "2"); // ADM-22 BR-08
    saveParam("auth.password.max_failures", "3", "10.20.30.40").andExpect(status().isOk());

    mvc.perform(
            get("/admin/audit-logs")
                .header("Authorization", bearer())
                .param("action", "SYSTEM_PARAMETER_UPDATE")
                .param("targetId", "auth.password.max_failures")
                .param("size", "5"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items[0].actor").value("zt-adm-main@test.invalid"))
        .andExpect(jsonPath("$.items[0].actorRole").value("ADMIN"))
        .andExpect(jsonPath("$.items[0].ipAddress").value("10.20.30.40"))
        .andExpect(jsonPath("$.items[0].action").value("SYSTEM_PARAMETER_UPDATE"))
        .andExpect(jsonPath("$.items[0].oldValue").value("5"))
        .andExpect(jsonPath("$.items[0].newValue").value("3"))
        .andExpect(jsonPath("$.items[0].occurredAt").isNotEmpty());
  }

  @Test
  void AT02_ADM25_khongCoApiSuaHoacXoaDongNhatKy() throws Exception {
    setParam("auth.password.warn_from", "2"); // ADM-22 BR-08
    saveParam("auth.password.max_failures", "3").andExpect(status().isOk());
    long logId =
        jdbc.queryForObject(
            "SELECT max(id) FROM admin_audit_log WHERE action = 'SYSTEM_PARAMETER_UPDATE'",
            Long.class);
    long before = jdbc.queryForObject("SELECT count(*) FROM admin_audit_log", Long.class);

    String url = "/admin/audit-logs/" + logId;
    for (var request :
        java.util.List.of(
            put(url).contentType(MediaType.APPLICATION_JSON).content("{\"newValue\":\"9\"}"),
            delete(url),
            post(url).contentType(MediaType.APPLICATION_JSON).content("{}"),
            delete("/admin/audit-logs"))) {
      mvc.perform(request.header("Authorization", bearer())).andExpect(status().is4xxClientError());
    }
    assertThat(jdbc.queryForObject("SELECT count(*) FROM admin_audit_log", Long.class))
        .isEqualTo(before);
    assertThat(
            jdbc.queryForObject(
                "SELECT after_value::text FROM admin_audit_log WHERE id = ?", String.class, logId))
        .contains("3");
  }

  @Test
  void AT02_ADM25_coSoDuLieuCungTuChoiSuaVaXoaDongNhatKy() {
    saveParamQuietly();
    long logId =
        jdbc.queryForObject(
            "SELECT max(id) FROM admin_audit_log WHERE action = 'SYSTEM_PARAMETER_UPDATE'",
            Long.class);

    org.assertj.core.api.Assertions.assertThatThrownBy(
            () -> jdbc.update("UPDATE admin_audit_log SET actor_id = 'x' WHERE id = ?", logId))
        .hasMessageContaining("chỉ được ghi thêm");
  }

  private void saveParamQuietly() {
    try {
      setParam("auth.password.warn_from", "2"); // ADM-22 BR-08
      saveParam("auth.password.max_failures", "3").andExpect(status().isOk());
    } catch (Exception e) {
      throw new IllegalStateException(e);
    }
  }

  // ---------- Dữ liệu và gọi API ----------

  private String bearer() {
    return "Bearer " + token;
  }

  private long createAdmin(String email, AdminRole role) {
    return jdbc.queryForObject(
        """
        INSERT INTO admin_account (email, full_name, role, status, password_hash)
        VALUES (?, 'Test', ?, 'ACTIVE', ?) RETURNING id
        """,
        Long.class,
        email,
        role.name(),
        passwordEncoder.encode(PASSWORD));
  }

  private String tokenOf(long id, AdminRole role) {
    Instant now = Instant.now();
    long session =
        jdbc.queryForObject(
            """
            INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)
            VALUES (?, gen_random_uuid()::text, ?, ?) RETURNING id
            """,
            Long.class,
            id,
            Timestamp.from(now),
            Timestamp.from(now.plusSeconds(3600)));
    return jwtService.issueAdminToken(id, session, role, null, now.plusSeconds(3600)).value();
  }

  /** AT-02 của ADM-23: không còn Quản trị đang hoạt động nào khác ngoài tài khoản gọi API. */
  private void onlyAdministrator() {
    jdbc.update(
        "UPDATE admin_account SET status = 'LOCKED' WHERE role = 'ADMIN' AND id <> ?", adminId);
  }

  @jakarta.persistence.PersistenceContext jakarta.persistence.EntityManager em;

  private String statusOf(long id) {
    em.flush();
    return jdbc.queryForObject("SELECT status FROM admin_account WHERE id = ?", String.class, id);
  }

  private long city(String code) {
    return jdbc.queryForObject(
        "INSERT INTO city (code, name, short_name, created_at) VALUES (?, ?, 'ZT', now())"
            + " RETURNING id",
        Long.class,
        code,
        code);
  }

  private ResultActions createSeason(long city, String name, String start, int weeks)
      throws Exception {
    return mvc.perform(
        post("/admin/seasons")
            .header("Authorization", bearer())
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                """
                {"cityId":%d,"name":"%s","startDate":"%s","weeks":%d,"publish":false}"""
                    .formatted(city, name, start, weeks)));
  }

  private long publishedSeason(long city, String name, LocalDate start, LocalDate end) {
    long season =
        jdbc.queryForObject(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, ?, ?, ?, now() - interval '60 days') RETURNING id",
            Long.class,
            city,
            name,
            start,
            end);
    int weeks = (int) ((end.toEpochDay() - start.toEpochDay() + 1) / 7);
    for (int no = 1; no <= weeks; no++) {
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
              + " VALUES (?, ?, ?::date, (?::date + 7))",
          season,
          no,
          start.plusDays(7L * (no - 1)),
          start.plusDays(7L * (no - 1)));
    }
    return season;
  }

  private ResultActions saveParam(String key, String value) throws Exception {
    return saveParam(key, value, null);
  }

  private ResultActions saveParams(java.util.Map<String, String> values) throws Exception {
    String changes =
        values.entrySet().stream()
            .map(e -> "{\"key\":\"%s\",\"value\":\"%s\"}".formatted(e.getKey(), e.getValue()))
            .collect(java.util.stream.Collectors.joining(","));
    return mvc.perform(
        put("/admin/system-parameters")
            .header("Authorization", bearer())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"changes\":[" + changes + "]}"));
  }

  private ResultActions saveParam(String key, String value, String ip) throws Exception {
    return mvc.perform(
        put("/admin/system-parameters")
            .with(
                r -> {
                  if (ip != null) {
                    r.setRemoteAddr(ip);
                  }
                  return r;
                })
            .header("Authorization", bearer())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"changes\":[{\"key\":\"%s\",\"value\":\"%s\"}]}".formatted(key, value)));
  }

  private String paramValue(String key) {
    return jdbc.queryForObject(
        "SELECT param_value FROM system_parameter WHERE param_key = ?", String.class, key);
  }

  private ResultActions appLogin(String identifier, String password, String device)
      throws Exception {
    return mvc.perform(
        post("/auth/login")
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                "{\"identifier\":\"%s\",\"password\":\"%s\",\"device\":%s}"
                    .formatted(identifier, password, device)));
  }

  // ---------- ADM-22 Dọn dữ liệu đến hạn, ADM-02 Việc cần làm (QĐ-82) ----------

  @Test
  void AT03_ADM22_donDuLieuXoaTaiKhoanQuaHanVaDuLieuQuaThoiHanLuu() throws Exception {
    int days = params.getInt(vn.gotogether.settings.api.ParamKey.SYSTEM_DATA_RETENTION_DAYS);
    long a = appUser("zt_a22_a");
    long aRequest = deletionRequest(a, "now() - interval '1 day'");
    long b = appUser("zt_a22_b");
    // B đã khôi phục: yêu cầu bị hủy, tài khoản hoạt động
    jdbc.update(
        "INSERT INTO account_deletion_request (user_id, source, purge_after, status)"
            + " VALUES (?, 'APP', now() - interval '1 day', 'CANCELLED')",
        b);
    long oldAttempt = attempt(b, days + 1);
    long newAttempt = attempt(b, days - 1);
    long oldLog = securityLog(days + 1);
    long newLog = securityLog(days - 1);

    mvc.perform(post("/admin/due-data/clean").header("Authorization", bearer()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.accounts").value(org.hamcrest.Matchers.greaterThanOrEqualTo(1)))
        .andExpect(jsonPath("$.lastRunAt").isNotEmpty());

    assertThat(userStatus(a)).isEqualTo("DELETED");
    assertThat(
            jdbc.queryForObject(
                "SELECT status FROM account_deletion_request WHERE id = ?", String.class, aRequest))
        .isEqualTo("COMPLETED");
    assertThat(userStatus(b)).isEqualTo("ACTIVE");
    assertThat(latitude(oldAttempt)).isNull();
    assertThat(latitude(newAttempt)).isNotNull();
    assertThat(count("SELECT count(*) FROM security_event_log WHERE id = ?", oldLog)).isZero();
    assertThat(count("SELECT count(*) FROM security_event_log WHERE id = ?", newLog)).isOne();
    // BR-07: nhật ký chỉ ghi số lượng
    String reason =
        jdbc.queryForObject(
            "SELECT reason FROM admin_audit_log WHERE action = 'DATA_CLEANUP'"
                + " ORDER BY id DESC LIMIT 1",
            String.class);
    assertThat(reason).startsWith("Tài khoản: ").doesNotContain("zt_a22");
  }

  @Test
  void AT04_ADM22_khongCoDuLieuDenHanThiDonLaiKhongXoaGi() throws Exception {
    mvc.perform(post("/admin/due-data/clean").header("Authorization", bearer()))
        .andExpect(status().isOk());

    mvc.perform(get("/admin/due-data").header("Authorization", bearer()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.accounts").value(0))
        .andExpect(jsonPath("$.logs").value(0))
        .andExpect(jsonPath("$.checkinLocations").value(0))
        .andExpect(jsonPath("$.notifications").value(0));
    mvc.perform(post("/admin/due-data/clean").header("Authorization", bearer()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.accounts").value(0))
        .andExpect(jsonPath("$.logs").value(0))
        .andExpect(jsonPath("$.checkinLocations").value(0))
        .andExpect(jsonPath("$.notifications").value(0));
  }

  @Test
  void AT03_ADM02_viecCanLamDemMuaChoChotVaTaiKhoanQuaHan_vaiTroNoiDungKhongThay()
      throws Exception {
    long seasonsBefore = todo("$.seasonsToFinalize");
    long accountsBefore = todo("$.accountsDue");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    publishedSeason(city("ZT-T1"), "ZT chờ chốt", today.minusDays(30), today.minusDays(3));
    deletionRequest(appUser("zt_a02_a"), "now() - interval '1 day'");
    deletionRequest(appUser("zt_a02_b"), "now() - interval '2 days'");

    assertThat(todo("$.seasonsToFinalize")).isEqualTo(seasonsBefore + 1);
    assertThat(todo("$.accountsDue")).isEqualTo(accountsBefore + 2);

    long content = createAdmin("zt-a02-content@test.invalid", AdminRole.CONTENT);
    mvc.perform(
            get("/admin/dashboard/todo")
                .header("Authorization", "Bearer " + tokenOf(content, AdminRole.CONTENT)))
        .andExpect(status().isForbidden());
  }

  private long todo(String path) throws Exception {
    String body =
        mvc.perform(get("/admin/dashboard/todo").header("Authorization", bearer()))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return ((Number) com.jayway.jsonpath.JsonPath.read(body, path)).longValue();
  }

  private long appUser(String username) {
    return jdbc.queryForObject(
        "INSERT INTO app_user (username, email, email_normalized, display_name, status)"
            + " VALUES (?, ?, ?, 'ZT', 'ACTIVE') RETURNING id",
        Long.class,
        username,
        username + "@example.com",
        username + "@example.com");
  }

  /** Tài khoản chờ xóa với hạn xóa vĩnh viễn {@code purgeAfter} (biểu thức SQL). */
  private long deletionRequest(long user, String purgeAfter) {
    jdbc.update("UPDATE app_user SET status = 'PENDING_DELETION' WHERE id = ?", user);
    return jdbc.queryForObject(
        "INSERT INTO account_deletion_request (user_id, source, purge_after) VALUES (?, 'APP', "
            + purgeAfter
            + ") RETURNING id",
        Long.class,
        user);
  }

  private long attempt(long user, int daysAgo) {
    long city = city("ZT-AT" + daysAgo);
    LocalDate start = LocalDate.now().minusDays(7);
    long season = publishedSeason(city, "ZT lượt", start, start.plusDays(27));
    long week =
        jdbc.queryForObject(
            "SELECT id FROM season_week WHERE season_id = ? ORDER BY week_no LIMIT 1",
            Long.class,
            season);
    long mission =
        jdbc.queryForObject(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'X', 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
            Long.class,
            "ZT-AT" + daysAgo,
            city);
    long schedule =
        jdbc.queryForObject(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            Long.class,
            season,
            week,
            city,
            mission);
    long group =
        jdbc.queryForObject(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT', ?, ?) RETURNING id",
            Long.class,
            city,
            "ZA" + (1000 + daysAgo),
            user);
    return jdbc.queryForObject(
        "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
            + " submit_deadline_at, latitude, longitude, accuracy_m, checkin_at)"
            + " VALUES (?, ?, ?, ?, now(), 21.03, 105.85, 8, now() - make_interval(days => ?))"
            + " RETURNING id",
        Long.class,
        schedule,
        mission,
        group,
        user,
        daysAgo);
  }

  private long securityLog(int daysAgo) {
    return jdbc.queryForObject(
        "INSERT INTO security_event_log (event_type, ip_address, occurred_at)"
            + " VALUES ('LOGIN_SUCCESS', '10.0.0.1', now() - make_interval(days => ?))"
            + " RETURNING id",
        Long.class,
        daysAgo);
  }

  private String userStatus(long user) {
    return jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, user);
  }

  private Object latitude(long attempt) {
    return jdbc.queryForObject(
        "SELECT latitude FROM mission_attempt WHERE id = ?", Object.class, attempt);
  }

  private long count(String sql, long id) {
    return jdbc.queryForObject(sql, Long.class, id);
  }
}
