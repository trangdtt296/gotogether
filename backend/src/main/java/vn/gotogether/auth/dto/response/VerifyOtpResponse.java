package vn.gotogether.auth.dto.response;

import java.time.Instant;
import vn.gotogether.auth.dto.request.OtpFlow;

/**
 * Mã đúng (APP-04 luồng chính bước 5, 6): phiên dùng 1 lần cho APP-52 (luồng 1, BR-12) hoặc APP-50
 * (luồng 2, BR-07). App chỉ giữ token trong bộ nhớ, không lưu xuống máy.
 *
 * @param flow luồng của phiên
 * @param verificationToken mã phiên (chỉ trả 1 lần, máy chủ lưu dạng băm)
 * @param expiresAt phiên hết hạn lúc này
 */
public record VerifyOtpResponse(OtpFlow flow, String verificationToken, Instant expiresAt) {}
