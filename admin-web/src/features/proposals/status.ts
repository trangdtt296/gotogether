// BR-01: đúng 5 trạng thái của QĐ-58
export const PROPOSAL_STATUS = {
  SUBMITTED: { label: "Đã gửi", tone: "info" },
  NEEDS_INFO: { label: "Cần bổ sung", tone: "warning" },
  APPROVED: { label: "Đã duyệt", tone: "success" },
  SCHEDULED: { label: "Đã lên lịch", tone: "success" },
  REJECTED: { label: "Từ chối", tone: "neutral" },
} as const;

export const proposalQueryKeys = { all: ["admin", "proposals"] as const };
