package vn.gotogether.seasons.domain;

/** Trạng thái mùa (ADM-19 luồng chính bước 1), suy ra từ thời điểm công bố và ngày. */
public enum SeasonStatus {
  /** Chưa công bố: app không thấy. */
  DRAFT,
  UPCOMING,
  RUNNING,
  /** Đã qua ngày kết thúc; chốt bảng xếp hạng và mở poster do hệ thống tự làm. */
  ENDED,
  /** Hủy trước khi diễn ra. */
  CANCELLED
}
