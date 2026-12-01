/**
 * Module settings: Tham số hệ thống, trạng thái hệ thống, nhật ký quản trị (APP-47; ADM-22, 25).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "settings")
package vn.gotogether.settings;

import org.springframework.modulith.ApplicationModule;
