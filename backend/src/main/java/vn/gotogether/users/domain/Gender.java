package vn.gotogether.users.domain;

/** Giới tính trong hồ sơ (BR-10 của APP-05): Nam, Nữ, Khác, Không nói. */
public enum Gender {
  MALE,
  FEMALE,
  OTHER,
  /** "Không nói": lựa chọn hợp lệ cho người không muốn tiết lộ. */
  UNDISCLOSED
}
