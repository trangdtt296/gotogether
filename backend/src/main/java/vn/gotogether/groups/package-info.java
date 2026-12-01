/**
 * Module groups: Nhóm, thành viên, mời / tham gia (APP-11–16, 46; ADM-17).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "groups")
package vn.gotogether.groups;

import org.springframework.modulith.ApplicationModule;
