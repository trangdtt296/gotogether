/**
 * Module notifications: Thông báo trong app và push (APP-39; ADM-21).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "notifications")
package vn.gotogether.notifications;

import org.springframework.modulith.ApplicationModule;
