package vn.gotogether.shared.security;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.context.support.StaticMessageSource;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.web.GlobalExceptionHandler;

class PermissionInterceptorTest {

  @RestController
  static class FakeController {

    @RequiresPermission("ADM-16")
    @GetMapping("/admin/users")
    String users() {
      return "ok";
    }

    @RequiresPermission({"ADM-18", "ADM-18:VIEW"})
    @GetMapping("/admin/catalog")
    String catalog() {
      return "ok";
    }

    @RequiresPermission("ADM-09:SCAN")
    @GetMapping("/admin/vouchers/scan")
    String scan() {
      return "ok";
    }

    @GetMapping("/admin/quen-khai-bao")
    String undeclared() {
      return "ok";
    }

    @AuthenticatedAccess
    @GetMapping("/admin/me")
    String me() {
      return "ok";
    }

    @GetMapping("/app/home")
    String appHome() {
      return "ok";
    }
  }

  private final MockMvc mvc =
      MockMvcBuilders.standaloneSetup(new FakeController())
          .addInterceptors(new PermissionInterceptor())
          .setControllerAdvice(new GlobalExceptionHandler(new StaticMessageSource()))
          .build();

  @AfterEach
  void clear() {
    SecurityContextHolder.clearContext();
  }

  private static void loginAdmin(AdminRole role) {
    Jwt jwt =
        Jwt.withTokenValue("t")
            .header("alg", "HS256")
            .subject("1")
            .claim(CurrentPrincipal.CLAIM_TYPE, "ADMIN")
            .claim(CurrentPrincipal.CLAIM_SESSION, 9L)
            .claim(CurrentPrincipal.CLAIM_ROLE, role.name())
            .issuedAt(Instant.now())
            .expiresAt(Instant.now().plusSeconds(60))
            .build();
    SecurityContextHolder.getContext()
        .setAuthentication(new JwtAuthenticationToken(jwt, List.of()));
  }

  @Test
  void ADM23_kiemDuyetVaoDuocADM16() throws Exception {
    loginAdmin(AdminRole.MODERATOR);
    mvc.perform(get("/admin/users")).andExpect(status().isOk());
  }

  @Test
  void ADM23_noiDungKhongVaoDuocADM16() throws Exception {
    loginAdmin(AdminRole.CONTENT);
    mvc.perform(get("/admin/users")).andExpect(status().isForbidden());
  }

  @Test
  void ADM23_noiDungChiXemADM18() throws Exception {
    loginAdmin(AdminRole.CONTENT);
    mvc.perform(get("/admin/catalog")).andExpect(status().isOk());
  }

  @Test
  void QD63_nhanVienQuanChiVaoTrangQuetVoucher() throws Exception {
    loginAdmin(AdminRole.SHOP_STAFF);
    mvc.perform(get("/admin/vouchers/scan")).andExpect(status().isOk());
    mvc.perform(get("/admin/users")).andExpect(status().isForbidden());
    mvc.perform(get("/admin/catalog")).andExpect(status().isForbidden());
  }

  @Test
  void apiAdminChuaKhaiBaoQuyenThiTuChoi() throws Exception {
    loginAdmin(AdminRole.ADMIN);
    mvc.perform(get("/admin/quen-khai-bao")).andExpect(status().isForbidden());
    mvc.perform(get("/admin/me")).andExpect(status().isOk());
  }

  @Test
  void apiAppKhongCanKhaiBaoQuyen() throws Exception {
    mvc.perform(get("/app/home")).andExpect(status().isOk());
  }
}
