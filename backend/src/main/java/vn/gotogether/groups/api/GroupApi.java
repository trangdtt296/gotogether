package vn.gotogether.groups.api;

/** Thông tin nhóm cho module khác. */
public interface GroupApi {

  /** Số nhóm người dùng đang tham gia (3 ô số ở APP-40). */
  int countActiveGroups(long userId);
}
