package vn.gotogether.proposals.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.proposals.dto.request.SaveProposalRequest;
import vn.gotogether.proposals.dto.response.MyProposalList;
import vn.gotogether.proposals.dto.response.ProposalCreatedResponse;
import vn.gotogether.proposals.dto.response.ProposalDetailResponse;
import vn.gotogether.proposals.dto.response.ProposalFormResponse;
import vn.gotogether.proposals.service.ProposalQueryService;
import vn.gotogether.proposals.service.ProposalSubmitService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Đề xuất")
@RestController
@RequiredArgsConstructor
public class AppProposalController {

  private static final String BASE = ApiPaths.APP + "/proposals";

  private final ProposalSubmitService proposals;
  private final ProposalQueryService queries;

  @AuthenticatedAccess
  @Operation(summary = "Đề xuất của tôi (APP-31)")
  @GetMapping(BASE)
  public MyProposalList mine() {
    return queries.mine(CurrentPrincipal.accountId());
  }

  @AuthenticatedAccess
  @Operation(summary = "Chi tiết đề xuất (APP-44)")
  @GetMapping(BASE + "/{proposalId}")
  public ProposalDetailResponse detail(@PathVariable long proposalId) {
    return queries.detail(CurrentPrincipal.accountId(), proposalId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Rút đề xuất Đã gửi (APP-44 A3)")
  @DeleteMapping(BASE + "/{proposalId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void withdraw(@PathVariable long proposalId) {
    proposals.withdraw(CurrentPrincipal.accountId(), proposalId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Dữ liệu mở form đề xuất (APP-29)")
  @GetMapping(BASE + "/form")
  public ProposalFormResponse form(@RequestParam(required = false) Long proposalId) {
    return proposals.form(CurrentPrincipal.accountId(), proposalId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Gửi đề xuất nhiệm vụ (APP-29)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.CREATED)
  public ProposalCreatedResponse submit(@Valid @RequestBody SaveProposalRequest request) {
    return new ProposalCreatedResponse(proposals.submit(CurrentPrincipal.accountId(), request));
  }

  @AuthenticatedAccess
  @Operation(summary = "Sửa và gửi lại đề xuất Cần bổ sung (APP-29 A1)")
  @PutMapping(BASE + "/{proposalId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void resubmit(
      @PathVariable long proposalId, @Valid @RequestBody SaveProposalRequest request) {
    proposals.resubmit(CurrentPrincipal.accountId(), proposalId, request);
  }
}
