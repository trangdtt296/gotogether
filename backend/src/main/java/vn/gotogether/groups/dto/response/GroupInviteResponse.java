package vn.gotogether.groups.dto.response;

/**
 * Nội dung màn Mời thành viên (APP-13).
 *
 * @param avatarUrl {@code null} khi nhóm chưa có ảnh
 * @param maxMembers số thành viên tối đa (ADM-22); đủ rồi thì tạm ngừng nhận người mới (BR-06)
 * @param leader người đang xem là trưởng nhóm
 * @param inviteCode mã mời 6 ký tự, cố định (BR-01, BR-02)
 * @param inviteLink đường dẫn mời chứa mã, dùng để chia sẻ và tạo QR (BR-05)
 */
public record GroupInviteResponse(
    long id,
    String name,
    String avatarUrl,
    int memberCount,
    int maxMembers,
    boolean leader,
    String inviteCode,
    String inviteLink) {}
