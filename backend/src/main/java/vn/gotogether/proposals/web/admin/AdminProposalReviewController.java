package vn.gotogether.proposals.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest;
import vn.gotogether.proposals.dto.response.ProposalDecisionResponse;
import vn.gotogether.proposals.dto.response.ProposalReviewResponse;
import vn.gotogether.proposals.service.ProposalReviewService;
import vn.gotogether.proposals.service.ProposalReviewService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-07 Duyệt đề xuất. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Đề xuất")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-07")
public class AdminProposalReviewController {

  private static final String BASE = ApiPaths.ADMIN + "/proposals/{proposalId}";

  private final ProposalReviewService service;

  @Operation(summary = "Mở đề xuất và đánh dấu đang xem; gọi lại định kỳ (ADM-07, ADM-06 BR-03)")
  @PostMapping(BASE + "/review")
  public ProposalReviewResponse open(@PathVariable long proposalId) {
    return service.open(proposalId, CurrentPrincipal.accountId());
  }

  @Operation(summary = "Rời màn duyệt, gỡ đánh dấu (ADM-06 BR-03)")
  @DeleteMapping(BASE + "/review")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void close(@PathVariable long proposalId) {
    service.close(proposalId, CurrentPrincipal.accountId());
  }

  @Operation(summary = "Duyệt, yêu cầu bổ sung hoặc từ chối (ADM-07 AC-01)")
  @PostMapping(BASE + "/decision")
  public ProposalDecisionResponse decide(
      @PathVariable long proposalId,
      @Valid @RequestBody ProposalDecisionRequest body,
      HttpServletRequest request) {
    Actor actor =
        new Actor(
            CurrentPrincipal.accountId(),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr());
    return new ProposalDecisionResponse(service.decide(proposalId, body, actor));
  }
}
