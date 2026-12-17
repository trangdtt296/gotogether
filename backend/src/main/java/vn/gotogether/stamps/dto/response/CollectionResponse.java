package vn.gotogether.stamps.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Bộ sưu tập của tôi (APP-26): thành tích cá nhân qua mọi nhóm. Tên, ảnh, số nhóm lấy từ APP-40.
 *
 * @param stampCount tổng tem còn hiệu lực
 * @param rareStampCount tem hiếm (phát triển sau, QĐ-65, hiện luôn 0)
 * @param cityCount số thành phố có tem
 * @param approvedProposalCount số đề xuất nhiệm vụ đã được duyệt
 * @param cities nhiều tem nhất đứng đầu; gồm cả thành phố của nhóm đang tham gia dù chưa có tem
 * @param badges chỉ huy hiệu đang bật, theo thứ tự cấu hình
 */
public record CollectionResponse(
    int stampCount,
    int rareStampCount,
    int cityCount,
    int approvedProposalCount,
    List<CollectionCity> cities,
    List<CollectionBadge> badges) {

  /** BR-04: {@code percent} lấy thành phố nhiều tem nhất làm 100. */
  public record CollectionCity(long cityId, String name, int stampCount, int percent) {}

  /**
   * @param code mã ổn định để app chọn biểu tượng (vd FIRST_TRIP)
   * @param awardedAt {@code null} khi chưa đạt (A1)
   * @param progress tiến độ hiện tại, tối đa bằng {@code target}
   */
  public record CollectionBadge(
      String code,
      String name,
      String description,
      boolean earned,
      Instant awardedAt,
      int progress,
      int target) {}
}
