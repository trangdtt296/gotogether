package vn.gotogether.settings.api;

/** Danh sách tên đăng nhập dành riêng (ADM-22, BR-02 của APP-52). */
public interface ReservedUsernameApi {

  /** Tên đăng nhập (chữ thường) có nằm trong danh sách dành riêng không. */
  boolean isReserved(String username);
}
