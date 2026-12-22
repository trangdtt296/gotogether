import type { ScheduleGrid, ScheduleMission, ScheduleWeek, SlotName } from "./types";

/**
 * Thay đổi chưa lưu của lưới (ADM-05 AC-01, AC-02): chỉ giữ các ô khác với máy chủ.
 * Giá trị `null` = gỡ nhiệm vụ khỏi ô.
 */
export type Draft = Record<string, ScheduleMission | null>;

export type PlaceCheck =
  | { ok: true }
  | { ok: false; reason: "wrongSlot" | "locked" }
  | { ok: false; reason: "duplicate"; weekNo: number };

export const slotKey = (weekId: number, slot: SlotName) => `${weekId}:${slot}`;

const serverMission = (week: ScheduleWeek, slot: SlotName) =>
  week.slots.find((s) => s.slot === slot)?.mission ?? null;

/**
 * Ô không sửa được (BR-03): tuần đã kết thúc, hoặc tuần đang chạy mà ô đã có nhiệm vụ trên máy chủ.
 */
export const isFixed = (week: ScheduleWeek, slot: SlotName) =>
  week.locked || (week.addOnly && serverMission(week, slot) !== null);

/** Nhiệm vụ đang nằm trong ô, tính cả thay đổi chưa lưu. */
export function missionAt(week: ScheduleWeek, slot: SlotName, draft: Draft) {
  const key = slotKey(week.id, slot);
  return key in draft ? draft[key]! : serverMission(week, slot);
}

/** Nhiệm vụ → số tuần đang xếp, để kiểm tra BR-04 và đánh dấu ở danh sách bên phải. */
export function placedWeeks(grid: ScheduleGrid, draft: Draft) {
  const placed = new Map<number, number>();
  for (const week of grid.weeks) {
    for (const { slot } of week.slots) {
      const mission = missionAt(week, slot, draft);
      if (mission) placed.set(mission.id, week.weekNo);
    }
  }
  return placed;
}

/** Đặt (hoặc gỡ) nhiệm vụ ở một ô; ô trở về giá trị máy chủ thì bỏ khỏi bản nháp. */
export function setSlot(
  draft: Draft,
  grid: ScheduleGrid,
  weekId: number,
  slot: SlotName,
  mission: ScheduleMission | null,
): Draft {
  const week = grid.weeks.find((w) => w.id === weekId)!;
  const key = slotKey(weekId, slot);
  const next = { ...draft };
  if ((serverMission(week, slot)?.id ?? null) === (mission?.id ?? null)) delete next[key];
  else next[key] = mission;
  return next;
}

/** Các ô đổi, đúng dạng body của API lưu lịch. */
export function changesOf(draft: Draft) {
  return Object.entries(draft).map(([key, mission]) => {
    const [weekId, slot] = key.split(":");
    return { weekId: Number(weekId), slot: slot as SlotName, missionId: mission?.id ?? null };
  });
}

/**
 * Kiểm tra trước khi thả để báo ngay (V-01, V-04, V-05); máy chủ vẫn kiểm tra lại khi lưu.
 * `from` là ô đang cầm nhiệm vụ lên (kéo đổi chỗ): coi như đã rời khỏi ô đó.
 */
export function checkPlacement(
  grid: ScheduleGrid,
  draft: Draft,
  target: { week: ScheduleWeek; slot: SlotName },
  mission: ScheduleMission,
  from?: { weekId: number; slot: SlotName },
): PlaceCheck {
  const source = from && grid.weeks.find((w) => w.id === from.weekId);
  if (isFixed(target.week, target.slot) || (source && isFixed(source, from.slot))) {
    return { ok: false, reason: "locked" };
  }
  if (mission.difficulty !== target.slot) return { ok: false, reason: "wrongSlot" };
  let working = draft;
  if (from) working = setSlot(working, grid, from.weekId, from.slot, null);
  working = setSlot(working, grid, target.week.id, target.slot, null);
  const weekNo = placedWeeks(grid, working).get(mission.id);
  return weekNo === undefined ? { ok: true } : { ok: false, reason: "duplicate", weekNo };
}
