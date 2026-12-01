/**
 * Module leaderboard: Bảng xếp hạng, tiêu chí xếp hạng (APP-27, 28; QĐ-59).
 *
 * <p>Cấu trúc: api/ (module khác chỉ được gọi qua đây), web/app, web/admin, service, domain,
 * repository, dto/request, dto/response, mapper. Xem docs/conventions/backend.md.
 */
@ApplicationModule(displayName = "leaderboard")
package vn.gotogether.leaderboard;

import org.springframework.modulith.ApplicationModule;
