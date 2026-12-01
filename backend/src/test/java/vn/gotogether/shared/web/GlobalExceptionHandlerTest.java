package vn.gotogether.shared.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Locale;
import org.junit.jupiter.api.Test;
import org.springframework.context.support.StaticMessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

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
  }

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
}
