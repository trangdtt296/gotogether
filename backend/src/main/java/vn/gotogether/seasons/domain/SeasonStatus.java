package vn.gotogether.seasons.domain;

/**
 * Trạng thái mùa (ADM-19 luồng chính bước 1), suy ra từ thời điểm công bố, ngày và thời điểm chốt.
 */
public enum SeasonStatus {
  /** Chưa công bố: app không thấy. */
  DRAFT,
  UPCOMING,
  RUNNING,
  PENDING_FINALIZE,
  FINALIZED,
  /** Hủy trước khi diễn ra. */
  CANCELLED
}
