package vn.gotogether.auth.dto.response;

import vn.gotogether.shared.security.AdminRole;

/** Tài khoản quản trị đang đăng nhập (thanh trên, menu theo vai trò – ADM-01 BR-06). */
public record AdminMeResponse(
    long id, String email, String fullName, AdminRole role, Long sponsorId) {}
