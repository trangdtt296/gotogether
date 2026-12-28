package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.stamps.dto.request.PosterSettingRequest;
import vn.gotogether.stamps.dto.response.CollectionResponse.CollectionBadge;
import vn.gotogether.stamps.service.CollectionService;
import vn.gotogether.stamps.service.PosterService;

/** Mẫu poster và huy hiệu (ADM-20), cùng phần app dùng ở APP-25, APP-26. */
@SpringBootTest
@Transactional
@TestPropertySource(properties = "app.storage.public-base-url=https://cdn.test")
class DesignAssetAcceptanceIntegrationTest {

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired PosterService posters;
  @Autowired CollectionService collections;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String content;
  long basic;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    content = token(AdminRole.CONTENT);
    basic = id("SELECT id FROM poster_template WHERE file_url_9x16 IS NULL");
    // DB dev có thể đã có mẫu khác đang bật
    jdbc.update("UPDATE poster_template SET enabled = (id = ?)", basic);
  }

  @Test
  void AT_01_ADM20_mauCoBanCuoiCungDangBat_khongTatDuoc() throws Exception {
    setEnabled(basic, false)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A20-02"));
    assertThat(enabled(basic)).isTrue();

    // Có mẫu khác đang bật thì tắt được
    long other = upload("Đêm phố", "LIGHT");
    setEnabled(other, true).andExpect(status().isOk());
    setEnabled(basic, false)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.enabled").value(false));
    setEnabled(other, false).andExpect(status().isConflict());
  }

  @Test
  void AC_01_ADM20_taiLen_mauTat_batLenThiAppDungDuoc() throws Exception {
    long id = upload("Đêm phố", "LIGHT");
    assertThat(enabled(id)).isFalse();
    long user = user();
    long city = city();
    assertThat(posters.poster(user, city, null).templates()).noneMatch(t -> t.id() == id);

    setEnabled(id, true).andExpect(status().isOk());

    var poster = posters.poster(user, city, null);
    var template = poster.templates().stream().filter(t -> t.id() == id).findFirst().orElseThrow();
    assertThat(template.name()).isEqualTo("Đêm phố");
    assertThat(template.textTone()).isEqualTo("LIGHT");
    assertThat(template.backgroundPortraitUrl())
        .matches("https://cdn\\.test/poster-templates/\\d{4}/\\d{2}/[0-9a-f]{32}\\.png");
    assertThat(template.backgroundSquareUrl()).startsWith("https://cdn.test/poster-templates/");
    // Người chưa chọn vẫn dùng mẫu Cơ bản
    assertThat(poster.templateId()).isEqualTo(basic);
    assertThat(auditActions("POSTER_TEMPLATE", id))
        .containsExactly("POSTER_TEMPLATE_CREATE", "POSTER_TEMPLATE_ENABLE");
  }

  @Test
  void V_01_ADM20_tepSaiDinhDangHoacKhung_MSG_A20_01() throws Exception {
    byte[] portrait = image("png", 1080, 1920);
    byte[] square = image("png", 1080, 1080);
    byte[] tooBig = Arrays.copyOf(square, 5 * 1024 * 1024 + 1);
    byte[] broken = Arrays.copyOf(square, 40);

    for (byte[][] files :
        List.of(
            new byte[][] {image("jpg", 1080, 1920), square},
            new byte[][] {square, square},
            new byte[][] {portrait, image("png", 1080, 1081)},
            new byte[][] {portrait, tooBig},
            new byte[][] {portrait, broken},
            new byte[][] {portrait, new byte[0]})) {
      send("Mẫu lỗi", "DARK", files[0], files[1])
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A20-01"));
    }
    send(" ", "DARK", portrait, square).andExpect(status().isBadRequest());
    assertThat(id("SELECT count(*) FROM poster_template WHERE name = 'Mẫu lỗi'")).isZero();
  }

  @Test
  void ADM20_suaTenMauChu_mauCoSanThiKhongSuaDuoc() throws Exception {
    long id = upload("Đêm phố", "LIGHT");
    save(id, "Biển xanh", "DARK")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.name").value("Biển xanh"))
        .andExpect(jsonPath("$.textTone").value("DARK"));
    save(basic, "Tên khác", "DARK").andExpect(status().isNotFound());
  }

  @Test
  void A3_APP25_luuMauChoRiengMinh_mauBiTatThiVeMauDangBat() throws Exception {
    long id = upload("Đêm phố", "LIGHT");
    setEnabled(id, true);
    long a = user();
    long b = user();
    long city = city();
    long season = season(city);

    assertThat(posters.saveSetting(a, setting(city, season, id)).templateId()).isEqualTo(id);
    // BR-06: người khác không đổi
    assertThat(posters.poster(b, city, season).templateId()).isEqualTo(basic);
    // Bản app cũ không gửi mẫu thì giữ mẫu đang lưu
    assertThat(posters.saveSetting(a, setting(city, season, null)).templateId()).isEqualTo(id);

    setEnabled(id, false);
    assertThat(posters.poster(a, city, season).templateId()).isEqualTo(basic);
    assertThat(posters.saveSetting(b, setting(city, season, id)).templateId()).isEqualTo(basic);
  }

  @Test
  void BR_02_ADM20_huyHieu_anTemHiem() throws Exception {
    mvc.perform(get("/admin/badges").header("Authorization", content))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$[*].code", hasItem("PATHFINDER")))
        .andExpect(jsonPath("$[*].code", not(hasItem("RARE_HUNTER"))));
    saveBadge(badge("RARE_HUNTER"), "Săn tem", "Mô tả", 1, true).andExpect(status().isNotFound());
  }

  @Test
  void BR_04_ADM20_doiNguong_khongThuHoi_tatThiAnVoiNguoiChuaDat() throws Exception {
    long pathfinder = badge("PATHFINDER");
    long earned = user();
    long other = user();
    jdbc.update("INSERT INTO user_badge (user_id, badge_id) VALUES (?, ?)", earned, pathfinder);

    saveBadge(pathfinder, "Người dẫn đường", "Có 9 đề xuất được duyệt", 9, true)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.threshold").value(9));
    assertThat(shown(earned).earned()).isTrue();
    assertThat(shown(other).earned()).isFalse();
    assertThat(shown(other).target()).isEqualTo(9);

    saveBadge(pathfinder, "Người dẫn đường", "Có 9 đề xuất được duyệt", 9, false)
        .andExpect(status().isOk());
    assertThat(shown(earned).earned()).isTrue();
    assertThat(shown(other)).isNull();
    assertThat(auditActions("BADGE", pathfinder)).hasSize(2).containsOnly("BADGE_UPDATE");
  }

  @Test
  void ADM20_huyHieuDuMua_giuNguyenNguong() throws Exception {
    long id = badge("FULL_SEASON");
    int before =
        jdbc.queryForObject("SELECT rule_threshold FROM badge WHERE id = ?", int.class, id);
    saveBadge(id, "Trọn mùa", "Có tem mọi tuần", 3, true)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.name").value("Trọn mùa"))
        .andExpect(jsonPath("$.thresholdEditable").value(false))
        .andExpect(jsonPath("$.threshold").value(before));
    saveBadge(badge("PATHFINDER"), "Tên", "Mô tả", 0, true).andExpect(status().isBadRequest());
  }

  @Test
  void AT_05_ADM20_themHuyHieu_batLenThiTraoVaHienHinhTrenApp() throws Exception {
    long coffee = id("SELECT id FROM stamp_icon WHERE icon_key = 'coffee'");
    String body =
        createBadge("Mọt cà phê", "STAMP_COUNT", coffee)
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.enabled").value(false))
            .andExpect(jsonPath("$.builtIn").value(false))
            .andExpect(jsonPath("$.stampIcon.key").value("coffee"))
            .andReturn()
            .getResponse()
            .getContentAsString();
    long id = ((Number) JsonPath.read(body, "$.id")).longValue();
    String code = JsonPath.read(body, "$.code");
    long user = user();
    // Mới tạo đang Tắt nên người chơi chưa thấy
    assertThat(shown(user, code)).isNull();

    saveBadge(id, "Mọt cà phê", "Có 2 tem", 2, true, coffee).andExpect(status().isOk());
    CollectionBadge shown = shown(user, code);
    assertThat(shown.earned()).isFalse();
    assertThat(shown.target()).isEqualTo(2);
    assertThat(shown.icon().key()).isEqualTo("coffee");
    assertThat(auditActions("BADGE", id)).containsExactly("BADGE_CREATE", "BADGE_UPDATE");

    // Tắt hình ở tab Tem: huy hiệu vẫn giữ hình và lưu được, huy hiệu mới không chọn được nữa
    jdbc.update("UPDATE stamp_icon SET enabled = FALSE WHERE id = ?", coffee);
    saveBadge(id, "Mọt cà phê", "Có 3 tem", 3, true, coffee)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.stampIcon.enabled").value(false));
    createBadge("Khác", "STAMP_COUNT", coffee).andExpect(status().isBadRequest());
  }

  @Test
  void AT_06_ADM20_huyHieuMoiBatBuocCoHinhVaDieuKienHopLe() throws Exception {
    long sea = id("SELECT id FROM stamp_icon WHERE icon_key = 'sea'");
    createBadge("Thiếu hình", "CITY_COUNT", null).andExpect(status().isBadRequest());
    createBadge("Tem hiếm", "RARE_STAMP_COUNT", sea).andExpect(status().isBadRequest());
    createBadge("Đủ mùa 2", "FULL_SEASON_WEEKS", sea).andExpect(status().isBadRequest());

    String body =
        createBadge("Dân biển", "CITY_COUNT", sea)
            .andExpect(status().isCreated())
            .andReturn()
            .getResponse()
            .getContentAsString();
    long id = ((Number) JsonPath.read(body, "$.id")).longValue();
    saveBadge(id, "Dân biển", "Mô tả", 2, true, null).andExpect(status().isBadRequest());
  }

  @Test
  void AT_07_ADM20_huyHieuCoSan_doiHinhRoiTraVeBieuTuongCoSan() throws Exception {
    long mountain = id("SELECT id FROM stamp_icon WHERE icon_key = 'mountain'");
    long pathfinder = badge("PATHFINDER");
    long user = user();
    saveBadge(pathfinder, "Người dẫn đường", "Mô tả", 5, true, mountain)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.builtIn").value(true));
    assertThat(shown(user).icon().key()).isEqualTo("mountain");
    saveBadge(pathfinder, "Người dẫn đường", "Mô tả", 5, true).andExpect(status().isOk());
    assertThat(shown(user).icon()).isNull();
  }

  @Test
  void AT_08_ADM20_xoaMauPoster_nguoiDangChonVeMauDangBat() throws Exception {
    long id = upload("Đêm phố", "LIGHT");
    setEnabled(id, true).andExpect(status().isOk());
    long user = user();
    long city = city();
    long season = season(city);
    jdbc.update(
        "INSERT INTO user_poster_setting (user_id, season_id, city_id, aspect, template_id)"
            + " VALUES (?, ?, ?, '9x16', ?)",
        user,
        season,
        city,
        id);

    delete("/admin/poster-templates/" + id).andExpect(status().isNoContent());
    assertThat(id("SELECT count(*) FROM poster_template WHERE id = ?", id)).isZero();
    assertThat(posters.poster(user, city, season).templateId()).isEqualTo(basic);
    assertThat(auditActions("POSTER_TEMPLATE", id)).contains("POSTER_TEMPLATE_DELETE");

    // Mẫu có sẵn không xóa được; mẫu tải lên là mẫu cuối cùng đang bật cũng không
    delete("/admin/poster-templates/" + basic).andExpect(status().isNotFound());
    long last = upload("Biển", "DARK");
    setEnabled(last, true).andExpect(status().isOk());
    setEnabled(basic, false).andExpect(status().isOk());
    delete("/admin/poster-templates/" + last)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A20-02"));
  }

  @Test
  void AT_08_AT_09_ADM20_xoaHuyHieu_daCoNguoiNhanThiKhong() throws Exception {
    long sea = id("SELECT id FROM stamp_icon WHERE icon_key = 'sea'");
    String body =
        createBadge("Dân biển", "CITY_COUNT", sea)
            .andExpect(status().isCreated())
            .andReturn()
            .getResponse()
            .getContentAsString();
    long id = ((Number) JsonPath.read(body, "$.id")).longValue();
    long user = user();
    jdbc.update("INSERT INTO user_badge (user_id, badge_id) VALUES (?, ?)", user, id);
    delete("/admin/badges/" + id)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A20-06"))
        .andExpect(jsonPath("$.params['lý do']").value("1 người đã nhận"));

    jdbc.update("DELETE FROM user_badge WHERE badge_id = ?", id);
    delete("/admin/badges/" + id).andExpect(status().isNoContent());
    assertThat(id("SELECT count(*) FROM badge WHERE id = ?", id)).isZero();
    assertThat(auditActions("BADGE", id)).containsExactly("BADGE_CREATE", "BADGE_DELETE");
    delete("/admin/badges/" + badge("PATHFINDER")).andExpect(status().isNotFound());
  }

  @Test
  void ADM20_chiQuanTriVaNoiDung() throws Exception {
    for (String path : List.of("/admin/poster-templates", "/admin/badges")) {
      mvc.perform(get(path).header("Authorization", token(AdminRole.ADMIN)))
          .andExpect(status().isOk());
      mvc.perform(get(path).header("Authorization", token(AdminRole.MODERATOR)))
          .andExpect(status().isForbidden());
    }
    mvc.perform(get("/admin/poster-templates").header("Authorization", content))
        .andExpect(jsonPath("$[?(@.builtIn)].name").value("Cơ bản"))
        .andExpect(jsonPath("$[?(@.builtIn)].backgroundPortraitUrl", hasItem(nullValue())));
  }

  private CollectionBadge shown(long user) {
    return shown(user, "PATHFINDER");
  }

  private CollectionBadge shown(long user, String code) {
    return collections.collection(user).badges().stream()
        .filter(b -> b.code().equals(code))
        .findFirst()
        .orElse(null);
  }

  private static PosterSettingRequest setting(long city, long season, Long template) {
    return new PosterSettingRequest(city, season, "9x16", null, template);
  }

  private long upload(String name, String tone) throws Exception {
    String body =
        send(name, tone, image("png", 1080, 1920), image("png", 1080, 1080))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.enabled").value(false))
            .andReturn()
            .getResponse()
            .getContentAsString();
    return ((Number) JsonPath.read(body, "$.id")).longValue();
  }

  private ResultActions send(String name, String tone, byte[] portrait, byte[] square)
      throws Exception {
    return mvc.perform(
        multipart("/admin/poster-templates")
            .file(new MockMultipartFile("portrait", "a.png", "image/png", portrait))
            .file(new MockMultipartFile("square", "b.png", "image/png", square))
            .param("name", name)
            .param("textTone", tone)
            .header("Authorization", content));
  }

  private ResultActions save(long id, String name, String tone) throws Exception {
    return putJson(
        "/admin/poster-templates/" + id,
        "{\"name\":\"%s\",\"textTone\":\"%s\"}".formatted(name, tone));
  }

  private ResultActions setEnabled(long id, boolean enabled) throws Exception {
    return putJson(
        "/admin/poster-templates/" + id + "/enabled", "{\"enabled\":%s}".formatted(enabled));
  }

  private ResultActions saveBadge(
      long id, String name, String description, int threshold, boolean enabled) throws Exception {
    return saveBadge(id, name, description, threshold, enabled, null);
  }

  private ResultActions saveBadge(
      long id, String name, String description, int threshold, boolean enabled, Long icon)
      throws Exception {
    return putJson(
        "/admin/badges/" + id,
        "{\"name\":\"%s\",\"description\":\"%s\",\"threshold\":%d,\"enabled\":%s,\"stampIconId\":%s}"
            .formatted(name, description, threshold, enabled, icon));
  }

  private ResultActions createBadge(String name, String rule, Long icon) throws Exception {
    return mvc.perform(
        post("/admin/badges")
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                "{\"name\":\"%s\",\"description\":\"Có 2 tem\",\"ruleType\":\"%s\",\"threshold\":2,\"stampIconId\":%s}"
                    .formatted(name, rule, icon))
            .header("Authorization", content));
  }

  private ResultActions delete(String path) throws Exception {
    return mvc.perform(MockMvcRequestBuilders.delete(path).header("Authorization", content));
  }

  private ResultActions putJson(String path, String body) throws Exception {
    return mvc.perform(
        put(path)
            .contentType(MediaType.APPLICATION_JSON)
            .content(body)
            .header("Authorization", content));
  }

  private static byte[] image(String format, int width, int height) throws Exception {
    ByteArrayOutputStream out = new ByteArrayOutputStream();
    ImageIO.write(new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB), format, out);
    return out.toByteArray();
  }

  private List<String> auditActions(String type, long id) {
    return jdbc.queryForList(
        "SELECT action FROM admin_audit_log WHERE target_type = ? AND target_id = ?"
            + " AND occurred_at > now() - interval '1 minute' ORDER BY id",
        String.class,
        type,
        String.valueOf(id));
  }

  private boolean enabled(long id) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject("SELECT enabled FROM poster_template WHERE id = ?", Boolean.class, id));
  }

  private long badge(String code) {
    return id("SELECT id FROM badge WHERE code = ?", code);
  }

  private long user() {
    return id(
        "INSERT INTO app_user (username, display_name, status)"
            + " VALUES (?, 'ZT20', 'ACTIVE') RETURNING id",
        "zt20." + seed + "." + sequence++);
  }

  private long city() {
    return id(
        "INSERT INTO city (code, name, short_name, created_at)"
            + " VALUES (?, 'ZT20', 'ZT', now()) RETURNING id",
        "X" + seed);
  }

  private long season(long city) {
    return id(
        "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
            + " VALUES (?, 'ZT mùa', '2020-10-05', '2020-12-27', now()) RETURNING id",
        city);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt20-" + seed + "-" + sequence++ + "@test.invalid",
            role.name());
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            account,
            Timestamp.from(expires));
    return "Bearer " + jwtService.issueAdminToken(account, session, role, null, expires).value();
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
