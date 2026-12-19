package vn.gotogether.proposals.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * APP-31 Đề xuất của tôi, mới nhất trên cùng.
 *
 * @param approvedCount số đề xuất Đã duyệt hoặc Đã lên lịch, cho mốc huy hiệu (BR-03)
 */
public record MyProposalList(int approvedCount, List<Item> items) {

  /**
   * @param cityName thành phố phát hành; chỉ có khi đã xếp lịch
   * @param weekNo tuần phát hành; chỉ có khi đã xếp lịch
   */
  public record Item(
      long id,
      String title,
      String status,
      Instant submittedAt,
      String reviewerNote,
      String cityName,
      Integer weekNo) {}
}
