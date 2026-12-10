package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotNull;
import vn.gotogether.shared.security.AdminRole;

/** Đổi vai trò tài khoản quản trị (ADM-23 A2). */
public record ChangeAdminRoleRequest(@NotNull AdminRole role) {}
