package vn.gotogether.shared.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import java.util.Locale;
import org.junit.jupiter.api.Test;
import org.springframework.context.support.StaticMessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

class GlobalExceptionHandlerTest {

  @RestController
  static class FakeController {
    @GetMapping("/lock")
    void lock() {
      throw new BusinessException(MsgCode.MSG_03_04, HttpStatus.LOCKED)
          .param("số lần tối đa", 5)
          .param("số phút", 15);
    }

    @GetMapping("/plain")
    void plain() {
      throw new BusinessException(MsgCode.MSG_03_03);
    }

    @GetMapping("/conflict")
    void conflict() {
      throw new ApiException(ErrorCode.CONFLICT, "Chưa gửi mã");
    }

    @GetMapping("/missing")
    void missing() {
      throw new NotFoundException("Chưa có văn bản");
    }

    @GetMapping("/boom")
    void boom() {
      throw new IllegalStateException("bí mật nội bộ");
    }

    @GetMapping("/denied")
    void denied() {
      throw new AccessDeniedException("x");
    }

    @GetMapping("/typed")
    void typed(@RequestParam int n) {}

    @PostMapping("/form")
    void form(@Valid @RequestBody Form body) {}
  }

  record Form(@NotBlank String name) {}

  private final MockMvc mvc;

  GlobalExceptionHandlerTest() {
    StaticMessageSource messages = new StaticMessageSource();
    Locale vi = Locale.forLanguageTag("vi");
    messages.addMessage(
        "MSG-03-04", vi, "Bạn đã nhập sai mật khẩu {số lần tối đa} lần. Khóa {số phút} phút.");
    messages.addMessage("MSG-03-03", vi, "Tên đăng nhập, email hoặc mật khẩu chưa đúng.");
    mvc =
        MockMvcBuilders.standaloneSetup(new FakeController())
            .setControllerAdvice(new GlobalExceptionHandler(messages))
            .build();
  }

  @Test
  void QD47_loiCoThamSoThiDienSoVaTraParams() throws Exception {
    mvc.perform(get("/lock"))
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-03-04"))
        .andExpect(jsonPath("$.detail").value("Bạn đã nhập sai mật khẩu 5 lần. Khóa 15 phút."))
        .andExpect(jsonPath("$.params['số lần tối đa']").value(5))
        .andExpect(jsonPath("$.params['số phút']").value(15));
  }

  @Test
  void loiKhongThamSoThiKhongCoParams() throws Exception {
    mvc.perform(get("/plain"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-03-03"))
        .andExpect(jsonPath("$.params").doesNotExist());
  }

  @Test
  void loiKyThuatLuonCoCode() throws Exception {
    mvc.perform(get("/conflict"))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("ERR_CONFLICT"))
        .andExpect(jsonPath("$.detail").value("Chưa gửi mã"));
    mvc.perform(get("/missing"))
        .andExpect(status().isNotFound())
        .andExpect(jsonPath("$.code").value("ERR_NOT_FOUND"));
    mvc.perform(get("/denied"))
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("ERR_FORBIDDEN"));
  }

  @Test
  void loi500KhongLoNoiDungNoiBo() throws Exception {
    mvc.perform(get("/boom"))
        .andExpect(status().isInternalServerError())
        .andExpect(jsonPath("$.code").value("ERR_INTERNAL"))
        .andExpect(jsonPath("$.detail").value("Hệ thống đang bận, vui lòng thử lại."));
  }

  @Test
  void loiValidationVaLoiChuanSpringCoCode() throws Exception {
    mvc.perform(post("/form").contentType(MediaType.APPLICATION_JSON).content("{\"name\":\"\"}"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("ERR_VALIDATION"))
        .andExpect(jsonPath("$.errors[0].field").value("name"));
    // JSON hỏng: lỗi chuẩn của Spring MVC
    mvc.perform(post("/form").contentType(MediaType.APPLICATION_JSON).content("{"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("ERR_BAD_REQUEST"));
    // Tham số sai kiểu
    mvc.perform(get("/typed").param("n", "abc"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("ERR_BAD_REQUEST"));
    // Sai method
    mvc.perform(delete("/plain"))
        .andExpect(status().isMethodNotAllowed())
        .andExpect(jsonPath("$.code").value("ERR_BAD_REQUEST"));
  }
}
