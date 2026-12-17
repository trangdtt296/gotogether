package vn.gotogether.proposals.api;

/** Đề xuất nhiệm vụ cho module khác. */
public interface ProposalApi {

  /** Số đề xuất của người dùng đã được duyệt (Đã duyệt hoặc Đã lên lịch), cho huy hiệu APP-26. */
  int countApproved(long userId);
}
