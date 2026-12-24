package vn.gotogether.auth.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Tóm tắt tài khoản sau khi mã đúng (ADM-24 luồng chính bước 4, BR-05).
 *
 * @param token {@code null} khi tài khoản đang chờ xóa (E2)
 * @param username {@code null} khi tài khoản chưa đặt tên đăng nhập
 * @param purgeAfter ngày xóa vĩnh viễn, chỉ có khi tài khoản đang chờ xóa
 */
public record WebDeletionSummary(
    String token, String username, List<WebDeletionGroup> groups, Instant purgeAfter) {

  /**
   * @param leader người này đang là trưởng nhóm
   */
  public record WebDeletionGroup(String name, boolean leader) {}
}
