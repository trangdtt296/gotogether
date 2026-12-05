package vn.gotogether.settings.api;

/** Định dạng nội dung Điều khoản / Chính sách (ADM-26). */
public enum LegalContentFormat {
  /** Văn bản thường, xuống dòng bằng {@code \n} (phiên bản đăng trước khi có trình soạn thảo). */
  TEXT,
  /** HTML từ trình soạn thảo có định dạng, máy chủ đã lọc chỉ giữ thẻ được phép. */
  HTML
}
