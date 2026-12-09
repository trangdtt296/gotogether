package vn.gotogether.settings.api;

/** Danh sách từ cấm (ADM-22) cho module khác, vd lọc tên và mô tả nhiệm vụ (BR-04 của ADM-04). */
public interface BannedWordApi {

  /** Văn bản có chứa từ cấm không (không phân biệt hoa thường). */
  boolean containsBannedWord(String text);
}
