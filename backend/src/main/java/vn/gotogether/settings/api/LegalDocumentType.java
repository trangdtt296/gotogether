package vn.gotogether.settings.api;

/** Loại văn bản người dùng phải đồng ý (QĐ-45, BR-10 của APP-03, ADM-26). */
public enum LegalDocumentType {
  /** Điều khoản sử dụng và Chính sách quyền riêng tư. */
  TERMS_PRIVACY,
  /** Chính sách dữ liệu nhạy cảm (vị trí GPS, ảnh có khuôn mặt). */
  SENSITIVE_DATA
}
