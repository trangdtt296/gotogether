package vn.gotogether.moderation.service;

import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** Lý do của thao tác xử lý vi phạm (ADM-16 V-01, ADM-17 V-02): 10–300 ký tự. */
final class ActionReason {

  private static final int MIN = 10;
  private static final int MAX = 300;

  private ActionReason() {}

  /** Trả lý do đã bỏ khoảng trắng đầu cuối; sai độ dài thì báo {@code error}. */
  static String check(String reason, MsgCode error) {
    String text = reason == null ? "" : reason.strip();
    int length = text.codePointCount(0, text.length());
    if (length < MIN || length > MAX) {
      throw new BusinessException(error);
    }
    return text;
  }
}
