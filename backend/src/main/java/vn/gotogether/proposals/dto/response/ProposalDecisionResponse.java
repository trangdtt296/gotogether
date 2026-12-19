package vn.gotogether.proposals.dto.response;

/**
 * @param missionId nhiệm vụ Nháp vừa tạo khi Duyệt, để mở ADM-04; {@code null} với quyết định khác
 */
public record ProposalDecisionResponse(Long missionId) {}
