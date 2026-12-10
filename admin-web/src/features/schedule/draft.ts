import type { ScheduleGrid, ScheduleMission, ScheduleWeek, SlotName } from "./types";

/**
 * Thay đổi chưa lưu của lưới (ADM-05 AC-01, AC-02): chỉ giữ các ô khác với máy chủ.
 * Giá trị `null` = gỡ nhiệm vụ khỏi ô.
 */
export type Draft = Record<string, ScheduleMission | null>;

export type PlaceCheck = { ok: true } | { ok: false; reason: "wrongSlot" | "locked" };

export const slotKey = (weekId: number, slot: SlotName) => `${weekId}:${slot}`;

const serverMission = (week: ScheduleWeek, slot: SlotName) =>
  week.slots.find((s) => s.slot === slot)?.mission ?? null;

/** Nhiệm vụ đang nằm trong ô, tính cả thay đổi chưa lưu. */
export function missionAt(week: ScheduleWeek, slot: SlotName, draft: Draft) {
  const key = slotKey(week.id, slot);
  return key in draft ? draft[key]! : serverMission(week, slot);
}

/** Nhiệm vụ → các tuần đang xếp, chỉ để hiện ở danh sách bên phải (một nhiệm vụ xếp nhiều lần được). */
export function placedWeeks(grid: ScheduleGrid, draft: Draft) {
  const placed = new Map<number, number[]>();
  for (const week of grid.weeks) {
    for (const { slot } of week.slots) {
      const mission = missionAt(week, slot, draft);
      if (mission) placed.set(mission.id, [...(placed.get(mission.id) ?? []), week.weekNo]);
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

/** Kiểm tra trước khi thả để báo ngay (V-01, V-05); máy chủ vẫn kiểm tra lại khi lưu. */
export function checkPlacement(
  target: { week: ScheduleWeek; slot: SlotName },
  mission: ScheduleMission,
): PlaceCheck {
  if (target.week.locked) return { ok: false, reason: "locked" };
  if (mission.difficulty !== target.slot) return { ok: false, reason: "wrongSlot" };
  return { ok: true };
}

/**
 * A2: chép nhiệm vụ của một tuần sang tuần chưa phát hành, chỉ điền chỗ trống. Chỗ đã có nhiệm vụ
 * và nhiệm vụ không còn Sẵn sàng thì bỏ qua và đếm lại để báo.
 */
export function copyWeek(
  draft: Draft,
  grid: ScheduleGrid,
  source: ScheduleWeek,
  target: ScheduleWeek,
) {
  let next = draft;
  let copied = 0;
  let skipped = 0;
  for (const { slot } of source.slots) {
    const mission = missionAt(source, slot, draft);
    if (!mission) continue;
    if (missionAt(target, slot, next) || !mission.placeable) {
      skipped += 1;
      continue;
    }
    next = setSlot(next, grid, target.id, slot, mission);
    copied += 1;
  }
  return { draft: next, copied, skipped };
}
