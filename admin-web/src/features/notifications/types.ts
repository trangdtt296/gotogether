import type { Schema } from "@/lib/api/client";

export type ManualPushRequest = Schema<"ManualPushRequest">;
export type ManualPushRow = Schema<"ManualPushRow">;
export type ManualPushPreview = Schema<"ManualPushPreview">;

export const historyKey = ["manual-pushes"] as const;

export const TITLE_MAX = 50;
export const BODY_MAX = 150;

export const AUDIENCES: { value: ManualPushRequest["audience"]; label: string }[] = [
  { value: "ALL", label: "Tất cả người chơi" },
  { value: "CITY", label: "Theo thành phố" },
  { value: "GROUP_MEMBERS", label: "Người có nhóm" },
  { value: "NO_GROUP", label: "Người chưa có nhóm" },
];

/** Tên công tắc ở APP-42; "Sự kiện và vé" ẩn ở MVP (BR-05). */
export const CATEGORIES: { value: ManualPushRequest["category"]; label: string }[] = [
  { value: "NEW_MISSION", label: "Nhiệm vụ mới và nhắc hạn" },
  { value: "GROUP_ACTIVITY", label: "Hoạt động của nhóm" },
  { value: "PROPOSAL_BADGE_VOUCHER", label: "Đề xuất, huy hiệu, voucher" },
];

export const TARGETS: { value: ManualPushRequest["target"]; label: string }[] = [
  { value: "HOME", label: "Trang chủ" },
  { value: "GROUPS", label: "Nhóm" },
  { value: "PASSPORT", label: "Hộ chiếu" },
  { value: "LEADERBOARD", label: "Bảng xếp hạng" },
  { value: "COLLECTION", label: "Bộ sưu tập" },
  { value: "PROPOSALS", label: "Đề xuất của tôi" },
];

export const labelOf = (options: { value: string; label: string }[], value: string) =>
  options.find((o) => o.value === value)?.label ?? value;

export const audienceLabel = (row: Pick<ManualPushRow, "audience" | "cityName">) =>
  row.audience === "CITY" && row.cityName ? row.cityName : labelOf(AUDIENCES, row.audience);

export const count = (n: number) => n.toLocaleString("vi-VN");
