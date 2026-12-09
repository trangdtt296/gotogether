import type { Tone } from "@/components/ui";
import type { Schema } from "@/lib/api/client";

export type Mission = Schema<"AdminMissionResponse">;
export type MissionDetail = Schema<"MissionDetailResponse">;
export type MissionEditorOptions = Schema<"MissionEditorOptionsResponse">;

export const missionQueryKeys = {
  all: ["admin", "missions"] as const,
  detail: (id: number) => ["admin", "missions", "detail", id] as const,
  options: ["admin", "missions", "options"] as const,
};

export const TYPE_LABEL: Record<Mission["type"], string> = {
  SINGLE_POINT: "Một điểm",
  CITY_FREE: "Tự do trong thành phố",
  SECRET: "Bí mật",
};

export const DIFFICULTY_LABEL: Record<Mission["difficulty"], string> = {
  EASY: "Dễ",
  MEDIUM: "Vừa",
  HARD: "Khó",
};

export const SOURCE_LABEL: Record<Mission["source"], string> = {
  INTERNAL: "Admin",
  PROPOSAL: "Đề xuất",
};

export const STATUS: Record<Mission["status"], { label: string; tone: Tone }> = {
  DRAFT: { label: "Nháp", tone: "neutral" },
  READY: { label: "Sẵn sàng", tone: "info" },
  SCHEDULED: { label: "Đã lên lịch", tone: "warning" },
  PUBLISHED: { label: "Đã phát hành", tone: "success" },
  ARCHIVED: { label: "Lưu trữ", tone: "neutral" },
};

/** V-01 (ADM-04): độ dài tên, mô tả khi Sẵn sàng. */
export const TITLE_MIN = 5;
export const TITLE_MAX = 60;
export const DESCRIPTION_MIN = 20;
export const DESCRIPTION_MAX = 500;
/** V-04: ảnh JPG / PNG. */
export const IMAGE_TYPES = ["image/jpeg", "image/png"] as const;

/** Địa chỉ xem ảnh: CDN nếu có, không thì qua API ảnh của admin (cùng phiên đăng nhập). */
export function missionImageSrc(
  key: string | null | undefined,
  url?: string | null,
): string | null {
  if (url) return url;
  if (!key) return null;
  return `/api/admin/missions/images/${key.replace(/^missions\//, "")}`;
}
