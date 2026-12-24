import type { Schema } from "@/lib/api/client";

export type ModerationItem = Schema<"ModerationItemDetail">;
export type Completion = Schema<"ReportedCompletion">;
export type Action = Schema<"ModerationDecisionRequest">["action"];

export const moderationQueryKeys = {
  all: ["admin", "moderation"] as const,
  lists: ["admin", "moderation", "list"] as const,
  counts: ["admin", "moderation", "counts"] as const,
  item: (id: number) => ["admin", "moderation", "item", id] as const,
};

/** Danh mục của APP-43; yêu cầu từ trang công khai không có danh mục. */
export const CATEGORY_LABEL: Record<NonNullable<ModerationItem["category"]>, string> = {
  SAFETY: "Sự cố an toàn",
  MISSION_INFO: "Lỗi thông tin, GPS nhiệm vụ",
  PAYMENT_TICKET: "Thanh toán, vé",
  APP_BUG: "Lỗi kỹ thuật",
  OTHER: "Khác",
};

export const categoryLabel = (category?: ModerationItem["category"]) =>
  category ? CATEGORY_LABEL[category] : "Gỡ ảnh";

// BR-01
export const STATUS = {
  NEW: { label: "Mới", tone: "info" },
  IN_PROGRESS: { label: "Đang xử lý", tone: "warning" },
  RESPONDED: { label: "Đã phản hồi", tone: "success" },
  CLOSED: { label: "Đã đóng", tone: "neutral" },
} as const;

export const ACTION_LABEL: Record<Action, string> = {
  HIDE_PHOTO: "Ẩn ảnh",
  CANCEL_COMPLETION: "Hủy lượt hoàn thành",
  LOCK_ACCOUNT: "Khóa tài khoản",
  DISMISS: "Không xử lý vi phạm",
};
