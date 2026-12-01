/**
 * Module proposals: Đề xuất nhiệm vụ và duyệt (APP-29–31, 44; ADM-06, 07).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "proposals")
package vn.gotogether.proposals;

import org.springframework.modulith.ApplicationModule;
