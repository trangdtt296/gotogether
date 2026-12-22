import type { Schema } from "@/lib/api/client";

export type ScheduleSeason = Schema<"ScheduleSeasonResponse">;
export type ScheduleGrid = Schema<"ScheduleGridResponse">;
export type ScheduleWeek = Schema<"ScheduleWeek">;
export type ScheduleMission = Schema<"ScheduleMission">;
export type ScheduleCandidate = Schema<"ScheduleCandidateResponse">;
export type SlotName = Schema<"ScheduleSlot">["slot"];

export const scheduleQueryKeys = {
  all: ["admin", "schedule"] as const,
  seasons: ["admin", "schedule", "seasons"] as const,
  grid: (seasonId: number, cityId: number) =>
    ["admin", "schedule", "grid", seasonId, cityId] as const,
  missions: (seasonId: number, cityId: number) =>
    ["admin", "schedule", "missions", seasonId, cityId] as const,
};

/**
 * QĐ-65: chỗ Bí mật phát triển sau nên đang ẩn khỏi lưới. Khi làm nhiệm vụ bí mật thì đổi thành
 * `true` để cột Bí mật (đang khóa) hiện lại; phần hiển thị và CSS đã sẵn.
 */
export const SECRET_SLOT_VISIBLE = false;

/** BR-01: 3 chỗ thường theo thứ tự hiển thị. */
export const SLOTS: SlotName[] = ["EASY", "MEDIUM", "HARD"];

export const SLOT_LABEL: Record<SlotName, string> = { EASY: "Dễ", MEDIUM: "Vừa", HARD: "Khó" };

export const SEASON_STATUS_LABEL: Record<ScheduleSeason["status"], string> = {
  DRAFT: "nháp",
  UPCOMING: "sắp diễn ra",
  RUNNING: "đang chạy",
  ENDED: "chờ chốt",
  FINALIZED: "đã chốt",
};
