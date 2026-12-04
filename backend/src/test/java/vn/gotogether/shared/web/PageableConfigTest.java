package vn.gotogether.shared.web;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.core.MethodParameter;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableHandlerMethodArgumentResolver;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.web.context.request.ServletWebRequest;

/**
 * Quy ước phân trang (docs/conventions/backend.md): {@code ?page=} bắt đầu từ 1, cỡ trang ≤ 100.
 */
@SpringBootTest
class PageableConfigTest {

  @Autowired PageableHandlerMethodArgumentResolver resolver;

  @SuppressWarnings("unused")
  void list(Pageable pageable) {}

  private Pageable resolve(String page, String size) throws Exception {
    MockHttpServletRequest request = new MockHttpServletRequest();
    request.setParameter("page", page);
    request.setParameter("size", size);
    MethodParameter param =
        new MethodParameter(getClass().getDeclaredMethod("list", Pageable.class), 0);
    return resolver.resolveArgument(param, null, new ServletWebRequest(request), null);
  }

  @Test
  void trang1LaTrangDau() throws Exception {
    assertThat(resolve("1", "20").getPageNumber()).isZero();
    assertThat(resolve("3", "20").getPageNumber()).isEqualTo(2);
  }

  @Test
  void coTrangToiDa100() throws Exception {
    assertThat(resolve("1", "500").getPageSize()).isEqualTo(100);
  }
}
