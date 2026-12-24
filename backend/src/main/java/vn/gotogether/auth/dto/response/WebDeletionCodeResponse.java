package vn.gotogether.auth.dto.response;

/**
 * Như nhau dù email có tài khoản hay không (ADM-24 E1). Trả khoảng thời gian thay vì giờ để không
 * phụ thuộc đồng hồ máy người dùng.
 */
public record WebDeletionCodeResponse(long ttlMinutes, long resendAfterSeconds) {}
