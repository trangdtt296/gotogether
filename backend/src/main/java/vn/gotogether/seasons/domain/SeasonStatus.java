package vn.gotogether.seasons.domain;

/** Trạng thái mùa (ADM-19 luồng chính bước 1), suy ra từ ngày và thời điểm chốt. */
public enum SeasonStatus {
  UPCOMING,
  RUNNING,
  PENDING_FINALIZE,
  FINALIZED
}
