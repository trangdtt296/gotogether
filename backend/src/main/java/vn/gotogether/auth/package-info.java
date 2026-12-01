/**
 * Module auth: Đăng nhập, đăng ký, OTP (APP-03, 04, 48–52; ADM-01).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "auth")
package vn.gotogether.auth;

import org.springframework.modulith.ApplicationModule;
