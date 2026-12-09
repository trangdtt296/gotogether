import type { Tone } from "@/components/ui";
import type { Schema } from "@/lib/api/client";

export type Mission = Schema<"AdminMissionResponse">;

export const missionQueryKeys = {
  all: ["admin", "missions"] as const,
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
