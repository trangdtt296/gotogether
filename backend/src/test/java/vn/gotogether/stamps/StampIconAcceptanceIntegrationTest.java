package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.missions.api.StampIcon;
import vn.gotogether.missions.service.MissionDetailService;
import vn.gotogether.missions.service.MissionLibraryService;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.stamps.api.StampApi;
import vn.gotogether.stamps.service.CityStampService;
import vn.gotogether.stamps.service.PassportService;
import vn.gotogether.stamps.service.StampDetailService;

/** Hình tem: danh sách (ADM-20), chọn ở nhiệm vụ (ADM-04), hiện trên app (APP-20, 22, 23, 45). */
@SpringBootTest
@Transactional
@TestPropertySource(properties = "app.storage.public-base-url=https://cdn.test")
class StampIconAcceptanceIntegrationTest {

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired StampApi stamps;
  @Autowired PassportService passports;
  @Autowired CityStampService cityStamps;
  @Autowired StampDetailService details;
  @Autowired MissionDetailService missions;
  @Autowired MissionLibraryService library;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String content;
  long city;
  long bowl;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    content = token(AdminRole.CONTENT);
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT hình tem', 'ZT', now()) RETURNING id",
            "X" + seed);
    bowl = id("SELECT id FROM stamp_icon WHERE icon_key = 'bowl'");
    jdbc.update("UPDATE stamp_icon SET enabled = TRUE WHERE id = ?", bowl);
  }

  @Test
  void AT_02_ADM20_themHinh_tatTruoc_batLenThiChonDuocONhiemVu() throws Exception {
    long id = upload("Thuyền thúng");
    options().andExpect(jsonPath("$.stampIcons[*].id", not(hasItem((int) id))));

    enable(id, true).andExpect(status().isOk()).andExpect(jsonPath("$.enabled").value(true));

    options()
        .andExpect(jsonPath("$.stampIcons[*].id", hasItem((int) id)))
        .andExpect(jsonPath("$.stampIcons[*].key", hasItem("bowl")));
    rename(id, "Thúng chai").andExpect(status().isOk());
    // BR-08
    assertThat(auditActions(id))
        .containsExactly("STAMP_ICON_CREATE", "STAMP_ICON_ENABLE", "STAMP_ICON_UPDATE");
  }

  @Test
  void AT_03_ADM20_tatHinh_nhiemVuVaTemDaNhanVanGiu_khongChonMoiDuoc() throws Exception {
    long id = upload("Thuyền thúng");
    enable(id, true);
    long mission = create(id);
    Stamped s = stamp(mission);
    enable(id, false).andExpect(status().isOk()).andExpect(jsonPath("$.missionCount").value(1));

    // Tem đã nhận vẫn giữ hình ở mọi màn
    var stamp =
        passports.passport(s.user(), city, s.season()).weeks().stream()
            .flatMap(w -> w.slots().stream())
            .filter(slot -> slot.stamp() != null)
            .findFirst()
            .orElseThrow()
            .stamp();
    // APP-22 STT 5
    assertThat(stamp.missionTitle())
        .isNotBlank()
        .isEqualTo(
            jdbc.queryForObject("SELECT title FROM mission WHERE id = ?", String.class, mission));
    StampIcon icon = stamp.icon();
    assertThat(icon.key()).startsWith("u-");
    assertThat(icon.imageUrl())
        .matches("https://cdn\\.test/stamp-icons/\\d{4}/\\d{2}/[0-9a-f]{32}\\.png");
    assertThat(details.detail(s.user(), mission).icon()).isEqualTo(icon);
    assertThat(missions.load(s.user(), mission).stampIcon()).isEqualTo(icon);
    assertThat(cityStamps.cityStamps(s.user(), city, s.season()).weeks().getFirst().slots())
        .anyMatch(slot -> icon.equals(slot.icon()));

    // Mở và lưu lại nhiệm vụ đang giữ hình đã tắt thì được
    mvc.perform(get("/admin/missions/" + mission).header("Authorization", content))
        .andExpect(jsonPath("$.stampIcon.name").value("Thuyền thúng"))
        .andExpect(jsonPath("$.stampIcon.enabled").value(false));
    save(mission, id, "EASY").andExpect(status().isOk());
    // Nhiệm vụ khác không chọn được
    send(id)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-A04-01"))
        .andExpect(jsonPath("$.params.errors[0].field").value("stampIconId"));
  }

  @Test
  void AT_04_ADM20_nenKhongTrongSuot_hoacTrong_MSG_A20_04() throws Exception {
    for (byte[] image : List.of(png(512, 512, true, true), png(512, 512, false, false))) {
      send("Hình lỗi", image)
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A20-04"));
    }
  }

  @Test
  void V_03_ADM20_saiDinhDangHoacKichThuoc_MSG_A20_01() throws Exception {
    byte[] ok = png(512, 512, false, true);
    byte[] svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"/>".getBytes();
    for (byte[] image :
        List.of(
            svg,
            png(511, 512, false, true),
            Arrays.copyOf(ok, 1024 * 1024 + 1),
            Arrays.copyOf(ok, 40),
            new byte[0])) {
      send("Hình lỗi", image)
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A20-01"));
    }
    send(" ", ok).andExpect(status().isBadRequest());
    assertThat(id("SELECT count(*) FROM stamp_icon WHERE name = 'Hình lỗi'")).isZero();
  }

  @Test
  void BR_06_ADM20_moiHinhCoSanDeuCoTepVe_khongDoiTenDuoc() throws Exception {
    List<String> keys =
        jdbc.queryForList(
            "SELECT icon_key FROM stamp_icon WHERE file_url IS NULL ORDER BY icon_key",
            String.class);
    try (var files = Files.list(Path.of("../contracts/design/stamps"))) {
      assertThat(files.map(f -> f.getFileName().toString().replace(".svg", "")))
          .containsExactlyInAnyOrderElementsOf(keys);
    }
    rename(bowl, "Tên khác").andExpect(status().isNotFound());
  }

  @Test
  void AT_03_ADM04_nhiemVuDaLenLich_khongDoiDuocHinhTem() throws Exception {
    long mission = create(bowl);
    long coffee = id("SELECT id FROM stamp_icon WHERE icon_key = 'coffee'");
    jdbc.update("UPDATE stamp_icon SET enabled = TRUE WHERE id = ?", coffee);
    save(mission, coffee, "EASY")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.stampIcon.key").value("coffee"));
    stamp(mission);

    for (Long icon : Arrays.asList(bowl, null)) {
      save(mission, icon, "EASY")
          .andExpect(status().isConflict())
          .andExpect(jsonPath("$.code").value("MSG-A04-07"));
    }
    save(mission, coffee, "EASY").andExpect(status().isOk());
  }

  @Test
  void AT_04_ADM04_khongChonHinh_vanLuuDuoc_temDungHinhTheoDoKho() throws Exception {
    long mission = create(null);
    Stamped s = stamp(mission);
    assertThat(details.detail(s.user(), mission).icon()).isNull();
    assertThat(missions.load(s.user(), mission).stampIcon()).isNull();
    send(987_654_321L).andExpect(jsonPath("$.params.errors[0].field").value("stampIconId"));
  }

  @Test
  void AT_05_ADM04_motHinhDungChoNhieuNhiemVu() throws Exception {
    long bread = id("SELECT id FROM stamp_icon WHERE icon_key = 'banh-mi'");
    jdbc.update("UPDATE stamp_icon SET enabled = TRUE WHERE id = ?", bread);
    int before =
        (int) id("SELECT count(*) FROM mission WHERE stamp_icon_id = ? AND NOT deleted", bread);
    create(bread);
    create(bread);
    options().andExpect(jsonPath("$.stampIcons[*].key", hasItem("banh-mi")));
    enable(bread, true).andExpect(jsonPath("$.missionCount").value(before + 2));
  }

  @Test
  void A1_ADM03_nhanBan_chepHinhTem_boHinhDaTat() throws Exception {
    long mission = create(bowl);
    assertThat(iconOfClone(mission)).isEqualTo(bowl);
    enable(bowl, false);
    assertThat(iconOfClone(mission)).isNull();
  }

  @Test
  void AT_08_AT_09_ADM20_xoaHinh_dangDungThiKhong_coSanThiKhong() throws Exception {
    long icon = upload("Thuyền thúng");
    enable(icon, true).andExpect(status().isOk());
    long mission = create(icon);
    delete(icon)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A20-06"))
        .andExpect(jsonPath("$.params['lý do']").value("1 nhiệm vụ đang dùng"));

    // Nhiệm vụ đã xóa khỏi kho không giữ hình lại; huy hiệu thì có
    jdbc.update("UPDATE mission SET deleted = TRUE WHERE id = ?", mission);
    jdbc.update("UPDATE badge SET stamp_icon_id = ? WHERE code = 'PATHFINDER'", icon);
    delete(icon)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.params['lý do']").value("1 huy hiệu đang dùng"));
    jdbc.update("UPDATE badge SET stamp_icon_id = NULL WHERE code = 'PATHFINDER'");
    delete(icon).andExpect(status().isNoContent());
    assertThat(id("SELECT count(*) FROM stamp_icon WHERE id = ?", icon)).isZero();
    assertThat(auditActions(icon)).contains("STAMP_ICON_DELETE");

    delete(id("SELECT id FROM stamp_icon WHERE icon_key = 'sea'")).andExpect(status().isNotFound());
  }

  @Test
  void ADM20_hinhTem_chiQuanTriVaNoiDung() throws Exception {
    mvc.perform(get("/admin/stamp-icons").header("Authorization", token(AdminRole.ADMIN)))
        .andExpect(status().isOk());
    mvc.perform(get("/admin/stamp-icons").header("Authorization", token(AdminRole.MODERATOR)))
        .andExpect(status().isForbidden());
  }

  // ---------------------------------------------------------------- dữ liệu

  private record Stamped(long user, long season) {}

  /** Xếp nhiệm vụ vào tuần đang chạy, một nhóm làm xong và nhận tem. */
  private Stamped stamp(long mission) {
    long user =
        id(
            "INSERT INTO app_user (username, display_name, status)"
                + " VALUES (?, 'ZT', 'ACTIVE') RETURNING id",
            "zticon." + seed + "." + sequence++);
    long season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT mùa', current_date - 1, current_date + 82, now()) RETURNING id",
            city);
    long week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
                + " VALUES (?, 1, now() - interval '1 day', now() + interval '6 days') RETURNING id",
            season);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            season,
            week,
            city,
            mission);
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT', ?, ?) RETURNING id",
            city,
            "" + seed,
            user);
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            schedule,
            mission,
            group,
            user);
    Instant now = Instant.now();
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'EASY', 1, 'zt.jpg', 2) RETURNING id",
            attempt,
            schedule,
            mission,
            season,
            week,
            city,
            group,
            user,
            Timestamp.from(now));
    stamps.award(
        new StampApi.Award(completion, mission, city, season, week, "ZT", now, List.of(user)));
    return new Stamped(user, season);
  }

  private Long iconOfClone(long mission) {
    var copy =
        library.cloneToCity(
            mission, city, new MissionLibraryService.Actor("1", "CONTENT", "127.0.0.1"));
    return jdbc.queryForObject(
        "SELECT stamp_icon_id FROM mission WHERE id = ?", Long.class, copy.id());
  }

  private long create(Long icon) throws Exception {
    return idOf(send(icon).andExpect(status().isCreated()));
  }

  private ResultActions send(Long icon) throws Exception {
    return mvc.perform(json(post("/admin/missions"), body(icon, "EASY")));
  }

  private ResultActions save(long mission, Long icon, String difficulty) throws Exception {
    return mvc.perform(json(put("/admin/missions/" + mission), body(icon, difficulty)));
  }

  private String body(Long icon, String difficulty) {
    return """
        {"title":"Ăn mì Quảng","description":"Cả nhóm cùng ăn một tô mì Quảng ở quán quen.",
         "cityId":%d,"type":"CITY_FREE","difficulty":"%s","stampIconId":%s,"status":"READY"}
        """
        .formatted(city, difficulty, icon);
  }

  private ResultActions options() throws Exception {
    return mvc.perform(get("/admin/missions/options").header("Authorization", content))
        .andExpect(status().isOk());
  }

  private long upload(String name) throws Exception {
    return idOf(
        send(name, png(512, 512, false, true))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.enabled").value(false))
            .andExpect(jsonPath("$.builtIn").value(false)));
  }

  private ResultActions send(String name, byte[] image) throws Exception {
    return mvc.perform(
        multipart("/admin/stamp-icons")
            .file(new MockMultipartFile("image", "a.png", "image/png", image))
            .param("name", name)
            .header("Authorization", content));
  }

  private ResultActions enable(long id, boolean enabled) throws Exception {
    return mvc.perform(
        json(put("/admin/stamp-icons/" + id + "/enabled"), "{\"enabled\":%s}".formatted(enabled)));
  }

  private ResultActions delete(long id) throws Exception {
    return mvc.perform(
        MockMvcRequestBuilders.delete("/admin/stamp-icons/" + id).header("Authorization", content));
  }

  private ResultActions rename(long id, String name) throws Exception {
    return mvc.perform(json(put("/admin/stamp-icons/" + id), "{\"name\":\"%s\"}".formatted(name)));
  }

  private MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String body) {
    return request
        .contentType(MediaType.APPLICATION_JSON)
        .content(body)
        .header("Authorization", content);
  }

  private static long idOf(ResultActions result) throws Exception {
    String body = result.andReturn().getResponse().getContentAsString();
    return ((Number) JsonPath.read(body, "$.id")).longValue();
  }

  private static byte[] png(int width, int height, boolean background, boolean drawing)
      throws Exception {
    BufferedImage image = new BufferedImage(width, height, BufferedImage.TYPE_INT_ARGB);
    Graphics2D g = image.createGraphics();
    if (background) {
      g.setColor(Color.WHITE);
      g.fillRect(0, 0, width, height);
    }
    if (drawing) {
      g.setColor(Color.BLACK);
      g.fillOval(100, 100, 300, 300);
    }
    g.dispose();
    ByteArrayOutputStream out = new ByteArrayOutputStream();
    ImageIO.write(image, "png", out);
    return out.toByteArray();
  }

  private List<String> auditActions(long id) {
    return jdbc.queryForList(
        "SELECT action FROM admin_audit_log WHERE target_type = 'STAMP_ICON' AND target_id = ?"
            + " AND occurred_at > now() - interval '1 minute' ORDER BY id",
        String.class,
        String.valueOf(id));
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zticon-" + seed + "-" + sequence++ + "@test.invalid",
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
