package vn.gotogether.notifications.domain;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

/** Màn hình đích của thông báo thủ công (ADM-21 STT 2): chỉ các màn mở được không cần tham số. */
@Getter
@RequiredArgsConstructor
public enum PushTarget {
  HOME("APP-07", "/home"),
  GROUPS("APP-11", "/groups"),
  PASSPORT("APP-22", "/passport"),
  LEADERBOARD("APP-27", "/leaderboard"),
  COLLECTION("APP-26", "/me/collection"),
  PROPOSALS("APP-31", "/me/proposals");

  /** Mã màn hình, lưu ở {@code target_screen}. */
  private final String screen;

  /** Đường dẫn trong app. */
  private final String route;
}
