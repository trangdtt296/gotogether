import type { Tone } from "@/components/ui";
import type { Schema } from "@/lib/api/client";

export type Season = Schema<"AdminSeasonResponse">;

export const seasonQueryKeys = {
  list: ["admin", "seasons"] as const,
  defaults: ["admin", "seasons", "defaults"] as const,
};
export type SeasonDefaults = Schema<"SeasonDefaultsResponse">;

/** Biểu mẫu: tên tối đa 40 ký tự. */
export const SEASON_NAME_MAX = 40;

/** Nhãn trạng thái mùa, dùng ở danh sách, chi tiết và biểu mẫu sửa. */
export const STATUS: Record<Season["status"], { label: string; tone: Tone }> = {
  DRAFT: { label: "Nháp", tone: "neutral" },
  UPCOMING: { label: "Sắp diễn ra", tone: "info" },
  RUNNING: { label: "Đang chạy", tone: "success" },
  // Màu tím chỉ để phân biệt với Nháp (xám)
  ENDED: { label: "Đã kết thúc", tone: "premium" },
  CANCELLED: { label: "Đã hủy", tone: "danger" },
};

/** Giá trị lạ (vd dữ liệu từ backend bản cũ) coi là đã kết thúc, không làm sập trang. */
export const statusOf = (status: Season["status"]) => STATUS[status] ?? STATUS.ENDED;
