package vn.gotogether.notifications.dto.response;

import java.time.Instant;
import vn.gotogether.notifications.domain.Audience;

/**
 * Một dòng lịch sử gửi (ADM-21 luồng chính 4).
 *
 * @param status SENDING, SENT, FAILED (gửi đẩy bị gián đoạn, thông báo vẫn có trong APP-39)
 * @param openedCount số người bấm mở, không tính “Đọc hết”
 */
public record ManualPushRow(
    long id,
    Instant sentAt,
    String senderName,
    Audience audience,
    String cityName,
    String category,
    String title,
    String body,
    String targetScreen,
    String status,
    int recipientCount,
    int pushedCount,
    int openedCount) {}
