package vn.gotogether.shared.security;

/**
 * Loại tài khoản trong access token (claim {@code typ}). Người chơi và admin tách hoàn toàn: token
 * APP không gọi được {@code /admin/**} và ngược lại (ADM-01 BR-01).
 */
public enum AccountType {
  APP,
  ADMIN;

  /** Authority Spring Security tương ứng, dùng trong {@code SecurityConfig}. */
  public String authority() {
    return "ACCOUNT_" + name();
  }
}
