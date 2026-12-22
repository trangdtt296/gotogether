package vn.gotogether.users.domain;

import java.util.regex.Pattern;
import vn.gotogether.shared.error.MsgCode;

/**
 * Quy tắc tên hiển thị (BR-02 của APP-05): 2 đến 30 ký tự sau khi bỏ khoảng trắng đầu, cuối và gộp
 * khoảng trắng liền nhau; chỉ gồm chữ (có dấu), số, khoảng trắng và {@code . _ -}. Không cần duy
 * nhất. Không kiểm tra từ cấm (V-04 bỏ ở MVP, quyết định ngày 05/12/2026, docs/ba-notes.md).
 */
public final class DisplayNamePolicy {

  public static final int MIN_LENGTH = 2;
  public static final int MAX_LENGTH = 30;

  private static final Pattern SPACES = Pattern.compile("\\s+");
  private static final Pattern ALLOWED = Pattern.compile("[\\p{L}\\p{M}\\p{N} ._-]+");

  private DisplayNamePolicy() {}

  /** Bỏ khoảng trắng đầu, cuối; gộp khoảng trắng liền nhau thành một (BR-02). */
  public static String normalize(String raw) {
    return raw == null ? "" : SPACES.matcher(raw.strip()).replaceAll(" ");
  }

  /** Mã MSG của lỗi đầu tiên với tên đã chuẩn hóa, hoặc {@code null} nếu hợp lệ. */
  public static MsgCode check(String normalized) {
    if (normalized.isEmpty()) {
      return MsgCode.MSG_05_01; // V-01
    }
    int length = normalized.codePointCount(0, normalized.length());
    if (length < MIN_LENGTH || length > MAX_LENGTH) {
      return MsgCode.MSG_05_02; // V-02
    }
    if (!ALLOWED.matcher(normalized).matches()) {
      return MsgCode.MSG_05_03; // V-03
    }
    return null;
  }
}
