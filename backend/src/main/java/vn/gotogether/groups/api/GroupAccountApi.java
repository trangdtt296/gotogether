package vn.gotogether.groups.api;

/** Nhóm của người dùng khi xóa tài khoản (APP-42, KAN-21). Chạy trong giao dịch của bên gọi. */
public interface GroupAccountApi {

  /**
   * Lúc yêu cầu xóa tài khoản (APP-16 BR-08): ở nhóm còn người khác thì quyền trưởng nhóm tự chuyển
   * cho thành viên vào nhóm sớm nhất, kèm các yêu cầu chờ duyệt. Người dùng vẫn giữ chỗ trong nhóm
   * trong 30 ngày chờ xóa (APP-42 BR-11); khôi phục tài khoản thì không lấy lại quyền (APP-03
   * BR-15).
   */
  void handOverLeadership(long userId);

  /**
   * Hết 30 ngày chờ xóa (APP-42 BR-03 mục 3): rời mọi nhóm (còn là trưởng nhóm thì chuyển quyền như
   * BR-08; là người cuối thì nhóm giải tán), hủy yêu cầu vào nhóm đang chờ, xóa nhật ký nhập sai mã
   * nhóm. Tem, ảnh kép, lượt hoàn thành giữ nguyên cho thành viên còn lại.
   */
  void removeDeletedAccount(long userId);
}
