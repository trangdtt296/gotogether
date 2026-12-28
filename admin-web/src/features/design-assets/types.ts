import type { Schema } from "@/lib/api/client";
import { fillMsgParams, requireMsg } from "@/lib/messages";

export type PosterTemplate = Schema<"AdminPosterTemplate">;
export type Badge = Schema<"AdminBadge">;
export type StampIcon = Schema<"AdminStampIcon">;
export type TextTone = PosterTemplate["textTone"];

export const templatesKey = ["poster-templates"] as const;
export const badgesKey = ["badges"] as const;

export const stampIconsKey = ["stamp-icons"] as const;

export const TEMPLATE_NAME_MAX = 30;
export const STAMP_ICON_NAME_MAX = 30;

export const TEXT_TONES: { value: TextTone; label: string }[] = [
  { value: "DARK", label: "Chữ tối, cho ảnh nền sáng" },
  { value: "LIGHT", label: "Chữ sáng, cho ảnh nền tối" },
];

/** Chỉ số xét huy hiệu; loại chỉ số cố định, chỉ sửa được ngưỡng (BR-04). */
export const BADGE_METRICS: Record<string, string> = {
  STAMP_COUNT: "Số tem",
  HARD_STAMP_COUNT: "Số nhiệm vụ Khó",
  CITY_COUNT: "Số thành phố có tem",
  APPROVED_PROPOSALS: "Số đề xuất được duyệt",
  CONSECUTIVE_WEEKS: "Số tuần liên tiếp có tem",
  FULL_SEASON_WEEKS: "Đủ mọi tuần của một mùa",
};

/** Điều kiện chọn được khi thêm huy hiệu (BR-09); "Đủ mùa" đã có sẵn và không có ngưỡng. */
export const NEW_BADGE_RULES = [
  "STAMP_COUNT",
  "HARD_STAMP_COUNT",
  "CITY_COUNT",
  "CONSECUTIVE_WEEKS",
  "APPROVED_PROPOSALS",
] as const;

export const savedMessage = (name: string) =>
  fillMsgParams(requireMsg("MSG-A20-03").body, { tên: name });

export const deletedMessage = (name: string) =>
  fillMsgParams(requireMsg("MSG-A20-07").body, { tên: name });

/** BR-10: đang được dùng thì chỉ tắt, không xóa. */
export const deleteBlockedMessage = (name: string, usage: string) =>
  fillMsgParams(requireMsg("MSG-A20-06").body, { tên: name, "lý do": usage });

/** Nơi đang dùng một hình, vd "3 nhiệm vụ, 1 huy hiệu đang dùng"; trống khi chưa nơi nào dùng. */
export function iconUsage({ missionCount, badgeCount }: StampIcon): string | undefined {
  const parts = [
    missionCount > 0 && `${missionCount} nhiệm vụ`,
    badgeCount > 0 && `${badgeCount} huy hiệu`,
  ].filter(Boolean);
  return parts.length > 0 ? `${parts.join(", ")} đang dùng` : undefined;
}
