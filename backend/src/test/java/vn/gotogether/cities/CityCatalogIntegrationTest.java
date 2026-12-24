package vn.gotogether.cities;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.persistence.EntityManager;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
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
import vn.gotogether.cities.dto.response.ProvinceResponse;
import vn.gotogether.cities.service.CityAdminService;
import vn.gotogether.shared.security.AdminRole;

/** Danh mục thành phố (ADM-18). */
@SpringBootTest
@Transactional
class CityCatalogIntegrationTest {

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired EntityManager entityManager;
  @Autowired JwtService jwtService;
  @Autowired CityAdminService service;

  @Test
  void ADM18_A1_themVaDoiTinh_tenLayTheoTinh() throws Exception {
    MockMvc mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    String token = "Bearer " + adminToken();
    List<ProvinceResponse> free =
        service.listProvinces().stream().filter(p -> p.cityId() == null).limit(2).toList();

    mvc.perform(
            post("/admin/cities")
                .header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"code\":\"ZT18CAT\",\"provinceCode\":\"%s\"}".formatted(free.get(0).code())))
        .andExpect(status().is2xxSuccessful())
        .andExpect(jsonPath("$.name").value(free.get(0).shortName()));
    Long id = jdbc.queryForObject("SELECT id FROM city WHERE code = 'ZT18CAT'", Long.class);

    // BR-05: cùng tỉnh thì giữ tên đang có
    jdbc.update("UPDATE city SET name = 'ZT18 cu' WHERE id = ?", id);
    entityManager.clear();
    update(mvc, token, id, free.get(0).code()).andExpect(jsonPath("$.name").value("ZT18 cu"));

    // BR-05: đổi tỉnh thì đổi tên theo
    update(mvc, token, id, free.get(1).code())
        .andExpect(jsonPath("$.name").value(free.get(1).shortName()));
  }

  private ResultActions update(MockMvc mvc, String token, long id, String province)
      throws Exception {
    return mvc.perform(
            put("/admin/cities/" + id)
                .header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"provinceCode\":\"%s\"}".formatted(province)))
        .andExpect(status().is2xxSuccessful());
  }

  private String adminToken() {
    AdminRole role = AdminRole.ADMIN;
    long account =
        jdbc.queryForObject(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            Long.class,
            "zt18-" + System.nanoTime() + "-" + role + "@test.invalid",
            role.name());
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        jdbc.queryForObject(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            Long.class,
            account,
            Timestamp.from(expires));
    return jwtService.issueAdminToken(account, session, role, null, expires).value();
  }
}
