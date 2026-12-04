package vn.gotogether.shared.web;

import java.util.List;
import org.springframework.data.domain.Page;

/**
 * Kết quả danh sách có phân trang (mọi API danh sách đều phân trang). {@code page} bắt đầu từ 1,
 * khớp tham số {@code ?page=} (spring.data.web.pageable.one-indexed-parameters).
 */
public record PageResponse<T>(List<T> items, int page, int size, long totalItems, int totalPages) {

  public static <T> PageResponse<T> of(Page<T> page) {
    return new PageResponse<>(
        page.getContent(),
        page.getNumber() + 1,
        page.getSize(),
        page.getTotalElements(),
        page.getTotalPages());
  }
}
