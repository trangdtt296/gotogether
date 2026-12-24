package vn.gotogether.groups.api;

import java.util.List;

/**
 * Nhóm của người dùng khi khóa (ADM-16) hoặc xóa tài khoản (APP-42, KAN-21). Chạy trong giao dịch
 * của bên gọi.
 */
public interface GroupAccountApi {

  /** Các nhóm đang tham gia, để tóm tắt trước khi xóa tài khoản (ADM-24 luồng chính bước 4). */
  List<AccountGroup> groupsOf(long userId);

  /**
   * @param leader người này đang là trưởng nhóm
   */
  record AccountGroup(String name, boolean leader) {}

  /**
   * Lúc bị admin khóa hoặc yêu cầu xóa tài khoản (APP-16 BR-08): ở nhóm còn người khác thì quyền
   * trưởng nhóm tự chuyển cho thành viên vào nhóm sớm nhất, kèm các yêu cầu chờ duyệt. Người dùng
   * vẫn giữ chỗ trong nhóm trong 30 ngày chờ xóa (APP-42 BR-11); khôi phục tài khoản thì không lấy
   * lại quyền (APP-03 BR-15).
   */
  void handOverLeadership(long userId);

  /**
   * Lúc được mở khóa (ADM-16 A1): nhóm nào đang có trưởng nhóm bị khóa thì người này nhận quyền, để
   * nhóm không kẹt khi mọi thành viên từng bị khóa (APP-16 BR-08).
   */
  void takeOverFromLockedLeader(long userId);

  /**
   * Hết 30 ngày chờ xóa (APP-42 BR-03 mục 3): rời mọi nhóm (còn là trưởng nhóm thì chuyển quyền như
   * BR-08; là người cuối thì nhóm giải tán), hủy yêu cầu vào nhóm đang chờ, xóa nhật ký nhập sai mã
   * nhóm. Tem, ảnh kép, lượt hoàn thành giữ nguyên cho thành viên còn lại.
   */
  void removeDeletedAccount(long userId);
}
