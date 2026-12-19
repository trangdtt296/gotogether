package vn.gotogether.proposals.dto.request;

import jakarta.validation.constraints.NotNull;
import java.util.Set;

/**
 * Quyết định ở ADM-07.
 *
 * @param note bắt buộc khi Cần bổ sung / Từ chối (V-01)
 * @param checklist các mục đã tích, phải đủ khi Duyệt (V-02)
 */
public record ProposalDecisionRequest(
    @NotNull Decision decision, String note, Set<ChecklistItem> checklist) {

  public enum Decision {
    APPROVE,
    NEEDS_INFO,
    REJECT
  }

  public enum ChecklistItem {
    SAFE,
    LEGAL,
    AGE_16,
    NO_HIDDEN_ADS,
    VERIFIABLE
  }
}
