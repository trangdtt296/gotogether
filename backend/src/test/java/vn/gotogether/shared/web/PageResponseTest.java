package vn.gotogether.shared.web;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;

/** Trang bắt đầu từ 1 ở response, khớp tham số {@code ?page=} (one-indexed-parameters). */
class PageResponseTest {

  @Test
  void trangDauLa1() {
    PageResponse<String> res =
        PageResponse.of(new PageImpl<>(List.of("a", "b"), PageRequest.of(0, 2), 5));
    assertThat(res.page()).isEqualTo(1);
    assertThat(res.size()).isEqualTo(2);
    assertThat(res.totalItems()).isEqualTo(5);
    assertThat(res.totalPages()).isEqualTo(3);
  }

  @Test
  void trangThuBa() {
    PageResponse<String> res =
        PageResponse.of(new PageImpl<>(List.of("e"), PageRequest.of(2, 2), 5));
    assertThat(res.page()).isEqualTo(3);
  }
}
