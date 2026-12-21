package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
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
import vn.gotogether.settings.api.SystemParameterApi;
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
  void AT04_ADM19_muaKetThucDu1NgayDuocChotVaMoPoster_muaVuaKetThucThiChua() throws Exception {
    long city = city("ZT-S4");
    LocalDate today = LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
    // Kết thúc 3 ngày trước: đã đủ 1 ngày; kết thúc hôm qua: chưa đủ 1 ngày
    long old = publishedSeason(city, "ZT cũ", today.minusDays(3 + 27), today.minusDays(3));
    long recent = publishedSeason(city, "ZT mới", today.minusDays(1 + 27), today.minusDays(1));

    closeJob();

    assertThat(
            jdbc.queryForObject(
                "SELECT finalized_at FROM season WHERE id = ?", Timestamp.class, old))
        .isNotNull();
    assertThat(
            jdbc.queryForObject(
                "SELECT poster_opened_at FROM season WHERE id = ?", Timestamp.class, old))
        .isNotNull();
    assertThat(
            jdbc.queryForObject(
                "SELECT finalized_at FROM season WHERE id = ?", Timestamp.class, recent))
        .isNull();
    assertThat(
            jdbc.queryForObject(
                "SELECT poster_opened_at FROM season WHERE id = ?", Timestamp.class, recent))
        .isNull();
  }

  @Disabled(
      "ADM-19 AT-03: cần ADM-15 (hủy một lượt cũ) để tạo tình huống; ADM-15 chưa làm. Bảng mùa đã"
          + " chốt đọc từ leaderboard_snapshot nên không đổi theo lượt, đã kiểm ở ADM-27 AT-03.")
  @Test
  void AT03_ADM19_muaDaChotThiHuyLuotCuKhongDoiBang() {}

  @Autowired vn.gotogether.seasons.service.SeasonAdminService seasonService;

  private void closeJob() {
    seasonService.closeEndedSeasons();
  }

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

    saveParam("auth.password.max_failures", "3").andExpect(status().isOk());
    params.evictCache(); // trong test chưa commit nên bỏ cache thủ công như sau commit thật

    String device = "{\"deviceId\":\"zt-adm22\",\"deviceName\":\"Pixel\",\"platform\":\"ANDROID\"}";
    for (int i = 1; i <= 2; i++) {
      appLogin(username, "Sai@Matkhau1", device).andExpect(jsonPath("$.code").value("MSG-03-03"));
    }
    // Lần sai thứ 3 khóa tạm, thông báo nêu "3 lần"
    appLogin(username, "Sai@Matkhau1", device)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-03-04"))
        .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.containsString("3 lần")));
    // Đúng mật khẩu trong lúc khóa vẫn bị chặn
    appLogin(username, PASSWORD, device).andExpect(jsonPath("$.code").value("MSG-03-04"));
  }

  // ---------- ADM-23 Tài khoản quản trị ----------

  @Test
  void AT02_ADM23_chiConMot_QuanTriThiKhongKhoaDuoc_MSGA2303() throws Exception {
    onlyAdministrator();

    mvc.perform(post("/admin/accounts/{id}/lock", adminId).header("Authorization", bearer()))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A23-03"));
    assertThat(statusOf(adminId)).isEqualTo("ACTIVE");
  }

  @Test
  void AT02_ADM23_conQuanTriKhacThiKhoaDuoc() throws Exception {
    onlyAdministrator();
    long other = createAdmin("zt-adm-other@test.invalid", AdminRole.ADMIN);

    mvc.perform(post("/admin/accounts/{id}/lock", other).header("Authorization", bearer()))
        .andExpect(status().isOk());
    assertThat(statusOf(other)).isEqualTo("LOCKED");
  }

  @Test
  void AT02_ADM23_haVaiTroQuanTriCuoiCungCungBiChan() throws Exception {
    onlyAdministrator();

    mvc.perform(
            put("/admin/accounts/{id}/role", adminId)
                .header("Authorization", bearer())
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"role\":\"CONTENT\"}"))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A23-03"));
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
}
