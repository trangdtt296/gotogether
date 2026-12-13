package vn.gotogether.groups.domain;

import java.util.regex.Pattern;
import vn.gotogether.shared.error.MsgCode;

/**
 * Quy tắc tên nhóm (BR-01 của APP-12): 2 đến 30 ký tự sau khi bỏ khoảng trắng đầu, cuối; gồm chữ
 * (có dấu), số, khoảng trắng, dấu câu và biểu tượng cảm xúc. Không cần duy nhất. Từ cấm kiểm tra
 * riêng (V-03).
 */
public final class GroupNamePolicy {

  public static final int MIN_LENGTH = 2;
  public static final int MAX_LENGTH = 30;

  // ‍ ghép biểu tượng cảm xúc (vd gia đình); dấu chọn kiểu emoji thuộc nhóm \p{M}
  private static final Pattern ALLOWED =
      Pattern.compile("[\\p{L}\\p{M}\\p{N}\\p{P}\\p{S} \\u200D]+");

  private GroupNamePolicy() {}

  public static String normalize(String raw) {
    return raw == null ? "" : raw.strip();
  }

  /** Mã MSG của lỗi đầu tiên với tên đã bỏ khoảng trắng đầu cuối, hoặc {@code null} nếu hợp lệ. */
  public static MsgCode check(String normalized) {
    if (normalized.isEmpty()) {
      return MsgCode.MSG_12_01; // V-01
    }
    int length = normalized.codePointCount(0, normalized.length());
    if (length < MIN_LENGTH || length > MAX_LENGTH) {
      return MsgCode.MSG_12_02; // V-02
    }
    if (!ALLOWED.matcher(normalized).matches()) {
      return MsgCode.MSG_12_03; // ký tự ngoài danh sách của BR-01
    }
    return null;
  }
}
