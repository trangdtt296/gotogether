package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.persistence.EntityManager;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-16. Chạy qua API và database {@code gotogether_dev}, mỗi
 * test rollback.
 */
@SpringBootTest(
    properties = "app.users.birth-date-key=dGVzdC1vbmx5LWJpcnRoLWRhdGUta2V5LTMyYnl0ZSE=")
@Transactional
class AdminUserAcceptanceIntegrationTest {

  private static final String REASON = "Gian lận ảnh nhiều lần";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired AppSessionService sessions;
  @Autowired EntityManager entityManager;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String moderator;
  String admin;
  long user;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    moderator = token(AdminRole.MODERATOR);
    admin = token(AdminRole.ADMIN);
    user = user("Minh Anh");
  }

  // ---------- Tìm ----------

  @Test
  void AT_01_ADM16_timEmailGmailMoiDinhDang_raTaiKhoan() throws Exception {
    jdbc.update(
        "UPDATE app_user SET email = ?, email_normalized = ? WHERE id = ?",
        "zt.anh" + seed + "+go@googlemail.com",
        "ztanh" + seed + "@gmail.com",
        user);
    for (String q :
        List.of("ztanh" + seed + "@gmail.com", " ZT.anh" + seed + "+x@GoogleMail.com ")) {
      search(q)
          .andExpect(jsonPath("$.totalItems").value(1))
          .andExpect(jsonPath("$.items[0].id").value(user));
    }
  }

  @Test
  void luongChinh1_ADM16_timTheoTenDangNhapTenHienThiMaTaiKhoan() throws Exception {
    String name = "ZTên " + seed;
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", name, user);
    String code = "GT-%06d".formatted(user);
    for (String q : List.of("@" + username(user), name.toLowerCase(), code, code.toLowerCase())) {
      search(q)
          .andExpect(jsonPath("$.items[0].id").value(user))
          .andExpect(jsonPath("$.items[0].code").value(code));
    }
    // Ký tự % tìm đúng nghĩa đen
    search("%" + seed + "%").andExpect(jsonPath("$.totalItems").value(0));
  }

  @Test
  void AT_06_ADM16_timKhongDauHoacCoDau_deuRa() throws Exception {
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Đỗ Thuỳ Trang " + seed, user);
    String decomposed = java.text.Normalizer.normalize("thuỳ", java.text.Normalizer.Form.NFD);
    for (String q :
        List.of("do thuy trang " + seed, "ĐỖ THUỲ TRANG " + seed, decomposed + " trang " + seed)) {
      search(q)
          .andExpect(jsonPath("$.totalItems").value(1))
          .andExpect(jsonPath("$.items[0].id").value(user));
    }
  }

  @Test
  void AT_07_ADM16_goCoDau_phaiKhopDungDau() throws Exception {
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Đỗ Thuỳ " + seed, user);
    for (String q : List.of("THUỲ " + seed, "đỗ thuỳ " + seed)) {
      search(q)
          .andExpect(jsonPath("$.totalItems").value(1))
          .andExpect(jsonPath("$.items[0].id").value(user));
    }
    // Hai kiểu đặt dấu của cùng một chữ
    search("thùy " + seed).andExpect(jsonPath("$.totalItems").value(1));
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Đỗ THÙY " + seed, user);
    search("thuỳ " + seed).andExpect(jsonPath("$.totalItems").value(1));
    for (String q : List.of("thuý " + seed, "thúy " + seed, "thụy " + seed)) {
      search(q).andExpect(jsonPath("$.totalItems").value(0));
    }
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Do Thuy " + seed, user);
    search("thuỳ " + seed).andExpect(jsonPath("$.totalItems").value(0));
    search("đo thuy " + seed).andExpect(jsonPath("$.totalItems").value(0));
  }

  @Test
  void AT_08_ADM16_goDauMotPhan_chuChuaGoDauVanRa() throws Exception {
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Đặng Mỹ " + seed, user);
    for (String q : List.of("đăng", "ĐĂNG", "đang", "đặng", "dăng", "dang", "đặng my")) {
      search(q + (q.endsWith("my") ? " " : " mỹ ") + seed)
          .andExpect(jsonPath("$.totalItems").value(1))
          .andExpect(jsonPath("$.items[0].id").value(user));
    }
    // Gõ dở một phần tên
    for (String name : List.of("Đặng", "Đăng", "Đăn")) {
      jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", seed + " " + name, user);
      search(seed + " đă").andExpect(jsonPath("$.totalItems").value(1));
    }
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Đặng Mỹ " + seed, user);
    for (String q : List.of("đằng", "đâng", "đẳng", "đạng")) {
      search(q + " mỹ " + seed).andExpect(jsonPath("$.totalItems").value(0));
    }
    // Chữ đ đã gõ thì không ra chữ d
    jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", "Dang Mỹ " + seed, user);
    search("đang mỹ " + seed).andExpect(jsonPath("$.totalItems").value(0));
  }

  @org.junit.jupiter.params.ParameterizedTest
  @org.junit.jupiter.params.provider.CsvSource({
    "trân, Trân Trần Trấn Trận, Tran Trăn",
    "nguyên, Nguyên Nguyễn Nguyện, Nguyen",
    "lê, Lê Lễ Lệ, Le Lẻ",
    "hô, Hồ Hổ Hộ, Ho Hơ Hò",
    "phơ, Phở, Phố Pho",
    "pho, Phở Phố Pho, Phu",
    "phở, Phở, Phố Pho Phơ",
    "hương, Hương Hường Hưởng, Huong Hướn",
    "linh, Linh Lĩnh, Lan",
    "my, Mỹ Mỵ, Mi"
  })
  void AT_08_ADM16_moiChuDeuTheoCungQuyTac(String keyword, String found, String missed)
      throws Exception {
    for (String name : (found + " " + missed).split(" ")) {
      jdbc.update("UPDATE app_user SET display_name = ? WHERE id = ?", seed + " " + name, user);
      int expected = List.of(found.split(" ")).contains(name) ? 1 : 0;
      search(seed + " " + keyword).andExpect(jsonPath("$.totalItems").value(expected));
      search(seed + " " + keyword.toUpperCase())
          .andExpect(jsonPath("$.totalItems").value(expected));
    }
  }

  @Test
  void AT_05_ADM16_tuKhoaTrong_lietKeMoiNguoiMoiThamGiaDungDau() throws Exception {
    // Người chưa điền hồ sơ cũng phải có trong danh sách
    long newest = user("ZT");
    jdbc.update("UPDATE app_user SET username = NULL, display_name = NULL WHERE id = ?", newest);
    call(moderator, get("/admin/users"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items[0].id").value(newest))
        .andExpect(jsonPath("$.items[1].id").value(user));
    search(" ").andExpect(jsonPath("$.items[0].id").value(newest));

    // BR-04
    jdbc.update("UPDATE app_user SET status = 'DELETED' WHERE id = ?", newest);
    search("").andExpect(jsonPath("$.items[0].id").value(user));
  }

  @Test
  void BR_04_ADM16_choXoaChiXem_daXoaHoacQuaHanThiKhongTraCuuDuoc() throws Exception {
    jdbc.update("UPDATE app_user SET status = 'PENDING_DELETION' WHERE id = ?", user);
    jdbc.update(
        "INSERT INTO account_deletion_request (user_id, source, status, requested_at, purge_after)"
            + " VALUES (?, 'APP', 'PENDING', now(), now() + interval '30 days')",
        user);
    detail(moderator, user)
        .andExpect(jsonPath("$.status").value("PENDING_DELETION"))
        .andExpect(jsonPath("$.purgeAfter").exists());
    lock(user, REASON).andExpect(status().isConflict());

    jdbc.update(
        "UPDATE account_deletion_request SET purge_after = now() - interval '1 day'"
            + " WHERE user_id = ?",
        user);
    call(moderator, get("/admin/users/{id}", user)).andExpect(status().isNotFound());
    call(moderator, get("/admin/users/{id}/groups", user)).andExpect(status().isNotFound());
    search(username(user)).andExpect(jsonPath("$.totalItems").value(0));

    long gone = user("ZT");
    jdbc.update("UPDATE app_user SET status = 'DELETED' WHERE id = ?", gone);
    call(moderator, get("/admin/users/{id}", gone)).andExpect(status().isNotFound());
  }

  // ---------- Khóa, mở khóa ----------

  @Test
  void AT_02_ADM16_khoaTaiKhoan_dangXuatCa2May_lamMoiPhienTraMsg01_05() throws Exception {
    IssuedSession phone = login(user, "may-1");
    IssuedSession tablet = login(user, "may-2");

    lock(user, REASON)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("LOCKED"))
        .andExpect(jsonPath("$.lockReason").value(REASON));

    for (IssuedSession s : List.of(phone, tablet)) {
      call(s.accessToken(), get("/app/me/profile")).andExpect(status().isUnauthorized());
      refresh(s).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("MSG-01-05"));
    }

    // Mở khóa rồi: phiên cũ vẫn hủy, báo hết phiên như thường để đăng nhập lại
    call(moderator, body(post("/admin/users/{id}/unlock", user), REASON))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("ACTIVE"));
    refresh(phone)
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-01-04"));
  }

  @Test
  void BR_01_ADM16_khoaTruongNhom_chuyenQuyenChoNguoiVaoSomNhatKhongBiKhoa() throws Exception {
    long second = user("Hai");
    long third = user("Ba");
    long group = group(user, second, third);
    lock(second, REASON).andExpect(status().isOk());
    assertThat(leader(group)).isEqualTo(user);

    lock(user, REASON).andExpect(status().isOk());
    assertThat(leader(group)).isEqualTo(third);

    // Mở khóa không lấy lại quyền khi trưởng nhóm mới đang hoạt động
    unlock(user);
    assertThat(leader(group)).isEqualTo(third);

    // Cả nhóm bị khóa: người được mở khóa đầu tiên nhận quyền
    lock(user, REASON);
    lock(third, REASON);
    unlock(second);
    assertThat(leader(group)).isEqualTo(second);
  }

  @Test
  void BR_01_ADM16_nhomMotNguoi_khoaVanLaTruongNhom() throws Exception {
    long group = group(user);
    lock(user, REASON).andExpect(status().isOk());
    assertThat(leader(group)).isEqualTo(user);
  }

  @Test
  void BR_02_ADM16_khoaMoKhoa_ghiNhatKyVaHienOTabViPham() throws Exception {
    lock(user, REASON);
    lock(user, REASON).andExpect(status().isConflict());
    unlock(user);

    assertThat(
            jdbc.queryForList(
                "SELECT action FROM admin_audit_log WHERE target_type = 'APP_USER'"
                    + " AND target_id = ? AND reason = ? ORDER BY id",
                String.class,
                String.valueOf(user),
                REASON))
        .containsExactly("USER_LOCK", "USER_UNLOCK");
    call(moderator, get("/admin/users/{id}/violations", user))
        .andExpect(jsonPath("$.totalItems").value(2))
        .andExpect(jsonPath("$.items[0].action").value("UNLOCK_ACCOUNT"))
        .andExpect(jsonPath("$.items[1].note").value(REASON));
  }

  @Test
  void V_01_ADM16_lyDoSaiDoDai_traMsgA16_05() throws Exception {
    for (String reason : List.of("", "Ngắn quá", "a".repeat(301))) {
      lock(user, reason)
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A16-05"));
    }
    lock(user, "a".repeat(300)).andExpect(status().isOk());
  }

  // ---------- Ngày sinh ----------

  @Test
  void A2_V_02_ADM16_suaNgaySinh_kiemTraTuoiVaBaoCao_chiQuanTri() throws Exception {
    long report = report(user);
    jdbc.update("UPDATE app_user SET birth_year = 2001 WHERE id = ?", user);
    LocalDate young = LocalDate.now().minusYears(15);

    birthDate(moderator, "1999-05-20", report).andExpect(status().isForbidden());
    birthDate(admin, "1999-05-20", report(user("Khác"))).andExpect(status().isConflict());
    birthDate(admin, young.toString(), report)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-A16-02"));
    birthDate(admin, "1999-05-20", report)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.birthDate").value("1999-05-20"));

    // BR-03: Kiểm duyệt chỉ thấy năm; nhật ký cũng chỉ ghi năm
    detail(moderator, user)
        .andExpect(jsonPath("$.birthYear").value(1999))
        .andExpect(jsonPath("$.birthDate").doesNotExist());
    assertThat(
            jdbc.queryForMap(
                "SELECT before_value #>> '{}' AS old, after_value #>> '{}' AS new, reason"
                    + " FROM admin_audit_log WHERE action = 'USER_BIRTH_DATE_UPDATE'"
                    + " AND target_id = ?",
                String.valueOf(user)))
        .containsEntry("old", "Năm sinh 2001")
        .containsEntry("new", "Năm sinh 1999")
        .containsEntry("reason", "Báo cáo #" + report);
  }

  // ---------- Tab, quyền ----------

  @Test
  void luongChinh3_ADM16_cacTabTraDuLieuCuaDungNguoi() throws Exception {
    long group = group(user);
    long report = report(user);
    call(moderator, get("/admin/users/{id}/groups", user))
        .andExpect(jsonPath("$.items[0].groupId").value(group))
        .andExpect(jsonPath("$.items[0].role").value("LEADER"));
    call(moderator, get("/admin/users/{id}/reports", user))
        .andExpect(jsonPath("$.totalItems").value(1))
        .andExpect(jsonPath("$.items[0].reportId").value(report));
    for (String tab : List.of("completions", "stamps", "proposals", "violations", "consents")) {
      call(moderator, get("/admin/users/{id}/" + tab, user))
          .andExpect(status().isOk())
          .andExpect(jsonPath("$.totalItems").value(0));
    }
  }

  @Test
  void quyen_ADM16_vaiTroNoiDungKhongVaoDuoc() throws Exception {
    String content = token(AdminRole.CONTENT);
    call(content, get("/admin/users").param("q", "a")).andExpect(status().isForbidden());
    call(content, body(post("/admin/users/{id}/lock", user), REASON))
        .andExpect(status().isForbidden());
  }

  // ---------- Dữ liệu mẫu ----------

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private long user(String name) {
    return id(
        "INSERT INTO app_user (username, display_name, status) VALUES (?, ?, 'ACTIVE')"
            + " RETURNING id",
        "zt16." + seed + "." + sequence++,
        name);
  }

  private String username(long user) {
    return jdbc.queryForObject("SELECT username FROM app_user WHERE id = ?", String.class, user);
  }

  private long report(long reporter) {
    return id(
        "INSERT INTO moderation_item (queue, reporter_user_id, category, description)"
            + " VALUES ('USER_REPORT', ?, 'OTHER', 'Xin sửa ngày sinh') RETURNING id",
        reporter);
  }

  /** Người đầu là trưởng nhóm, vào nhóm lần lượt theo thứ tự. */
  private long group(long... members) {
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT16', 'ZT', now()) RETURNING id",
            "Y" + seed);
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT nhóm', ?, ?) RETURNING id",
            city,
            "" + seed,
            members[0]);
    for (int i = 0; i < members.length; i++) {
      jdbc.update(
          "INSERT INTO group_member (group_id, city_id, user_id, role, joined_at)"
              + " VALUES (?, ?, ?, ?, now() - interval '1 day' + ? * interval '1 hour')",
          group,
          city,
          members[i],
          i == 0 ? "LEADER" : "MEMBER",
          i);
    }
    return group;
  }

  private long leader(long group) {
    return id(
        "SELECT user_id FROM group_member WHERE group_id = ? AND role = 'LEADER'"
            + " AND left_at IS NULL",
        group);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt16-" + seed + "-" + sequence++ + "@test.invalid",
            role.name());
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            account,
            Timestamp.from(expires));
    return jwtService.issueAdminToken(account, session, role, null, expires).value();
  }

  private IssuedSession login(long user, String device) {
    return sessions.create(
        user, LoginMethod.PASSWORD, new DeviceInfo(device, device, null, "10.0.0.1"));
  }

  private ResultActions refresh(IssuedSession s) throws Exception {
    entityManager.clear();
    return mvc.perform(
        post("/auth/refresh")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"refreshToken\":\"%s\"}".formatted(s.refreshToken())));
  }

  /** Test chạy trong một giao dịch: xóa bộ nhớ đệm JPA để mỗi lần gọi đọc lại như thật. */
  private ResultActions call(String token, MockHttpServletRequestBuilder request) throws Exception {
    entityManager.flush();
    entityManager.clear();
    return mvc.perform(request.header("Authorization", "Bearer " + token));
  }

  private ResultActions search(String q) throws Exception {
    return call(moderator, get("/admin/users").param("q", q)).andExpect(status().isOk());
  }

  private ResultActions detail(String token, long user) throws Exception {
    return call(token, get("/admin/users/{id}", user)).andExpect(status().isOk());
  }

  private ResultActions lock(long user, String reason) throws Exception {
    return call(moderator, body(post("/admin/users/{id}/lock", user), reason));
  }

  private void unlock(long user) throws Exception {
    call(moderator, body(post("/admin/users/{id}/unlock", user), REASON))
        .andExpect(status().isOk());
  }

  private ResultActions birthDate(String token, String date, long report) throws Exception {
    return call(
        token,
        put("/admin/users/{id}/birth-date", user)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"birthDate\":\"%s\",\"reportId\":%d}".formatted(date, report)));
  }

  private static MockHttpServletRequestBuilder body(
      MockHttpServletRequestBuilder request, String reason) {
    return request
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"reason\":\"%s\"}".formatted(reason));
  }
}
