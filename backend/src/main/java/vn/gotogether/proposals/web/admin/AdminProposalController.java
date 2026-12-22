package vn.gotogether.proposals.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.LocalDate;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.proposals.dto.response.AdminProposalResponse;
import vn.gotogether.proposals.service.ProposalQueueService;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-06 Hàng chờ đề xuất. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Đề xuất")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-06")
public class AdminProposalController {

  private final ProposalQueueService service;

  @Operation(summary = "Hàng chờ đề xuất, cũ nhất trên cùng (ADM-06 luồng chính, A1)")
  @GetMapping(ApiPaths.ADMIN + "/proposals")
  public PageResponse<AdminProposalResponse> search(
      @RequestParam(required = false) String q,
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) String status,
      @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
      @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.search(CurrentPrincipal.accountId(), q, cityId, status, from, to, page, size);
  }
}
