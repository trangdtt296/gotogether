/**
 * Module moderation: Báo cáo vi phạm, hỗ trợ và quản lý người dùng, nhóm (APP-43; ADM-15, 16, 17).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "moderation")
package vn.gotogether.moderation;

import org.springframework.modulith.ApplicationModule;
