/**
 * Module users: Người dùng, hồ sơ, đồng ý điều khoản (APP-05, 40–42; ADM-16, 23, 24, 26).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "users")
package vn.gotogether.users;

import org.springframework.modulith.ApplicationModule;
