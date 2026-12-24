package vn.gotogether.notifications.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.util.UUID;
import vn.gotogether.notifications.domain.Audience;
import vn.gotogether.notifications.domain.PushTarget;

/**
 * Thông báo thủ công (ADM-21). Độ dài tiêu đề, nội dung do service kiểm tra để trả MSG-A21-02.
 *
 * @param clientRequestId mã của một lần soạn; gửi lại cùng mã thì không gửi thêm lần nữa
 * @param cityId bắt buộc khi {@code audience} là CITY
 * @param category công tắc ở APP-42; không có ALWAYS (BR-04) và EVENT_TICKET (BR-05)
 */
public record ManualPushRequest(
    @NotNull UUID clientRequestId,
    @NotNull Audience audience,
    Long cityId,
    @NotNull @Pattern(regexp = "NEW_MISSION|GROUP_ACTIVITY|PROPOSAL_BADGE_VOUCHER") String category,
    String title,
    String body,
    @NotNull PushTarget target) {}
