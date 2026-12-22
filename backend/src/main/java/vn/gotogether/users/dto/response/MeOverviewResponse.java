package vn.gotogether.users.dto.response;

import java.time.Instant;

/**
 * Nội dung tab "Tôi" (APP-40): thông tin người dùng và 3 ô số.
 *
 * @param avatarUrl địa chỉ xem được của ảnh đại diện; {@code null} khi chưa có ảnh
 * @param cityName tên thành phố chính; {@code null} khi chưa có
 * @param joinedAt thời điểm tạo tài khoản (UTC); app hiển thị "tham gia từ tháng/năm" giờ Việt Nam
 * @param stampCount tổng tem còn hiệu lực, cùng số với APP-26 (AT-04)
 * @param groupCount số nhóm đang tham gia (APP-11)
 * @param badgeCount số huy hiệu đã nhận, cùng số với APP-26 (AT-04)
 */
public record MeOverviewResponse(
    String displayName,
    String avatarUrl,
    String cityName,
    Instant joinedAt,
    int stampCount,
    int groupCount,
    int badgeCount) {}
