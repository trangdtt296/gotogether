package vn.gotogether.proposals.dto.response;

/**
 * Dữ liệu mở form APP-29.
 *
 * @param weeklyLimit số đề xuất tối đa mỗi tuần (BR-06, ADM-22)
 * @param limitReached đã gửi đủ trong tuần này (E4); luôn {@code false} khi sửa
 * @param draft đề xuất "Cần bổ sung" đang sửa (A1); {@code null} khi gửi mới
 */
public record ProposalFormResponse(int weeklyLimit, boolean limitReached, ProposalDraft draft) {

  public record ProposalDraft(
      long id,
      String title,
      String description,
      long cityId,
      boolean free,
      Double latitude,
      Double longitude,
      String address,
      String difficulty,
      boolean showName,
      String reviewerNote) {}
}
