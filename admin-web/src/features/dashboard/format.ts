import type { Schema } from "@/lib/api/client";

export type Dashboard = Schema<"DashboardResponse">;

export const dashboardQueryKeys = { all: ["dashboard"] as const };

const number = new Intl.NumberFormat("vi-VN");
const rate = new Intl.NumberFormat("vi-VN", { minimumFractionDigits: 1, maximumFractionDigits: 1 });

export const formatNumber = (value: number) => number.format(value);

/** `42` → `42,0%`. */
export const formatRate = (value: number) => `${rate.format(value)}%`;

/** `2026-12` → `12/2026`. */
export const formatMonth = (month: string) => `${month.slice(5)}/${month.slice(0, 4)}`;

/** `2026-12-07` → `07/12`. */
export const formatDay = (date: string) => `${date.slice(8, 10)}/${date.slice(5, 7)}`;

/** BR-10: ít nhóm hoạt động hơn mức này thì chưa kết luận đạt ngưỡng hay không. */
export const MIN_GROUPS = 10;

/** Khoảng cách tới ngưỡng, tính bằng số nhóm để biết cần làm gì. */
export function targetGap(
  { activeGroups, achievedGroups, reached }: Dashboard["trend"][number],
  target: number,
): string {
  const needed = Math.ceil((target * activeGroups) / 100);
  if (!reached) {
    return `Cần thêm ${number.format(needed - achievedGroups)} nhóm có từ 2 lượt để đạt ngưỡng.`;
  }
  const spare = achievedGroups - needed;
  return spare > 0 ? `Vượt ngưỡng ${number.format(spare)} nhóm.` : "Vừa đủ ngưỡng.";
}

/** Số của kỳ trước để đối chiếu; không tính tăng giảm vì kỳ đang xem có thể chưa hết. */
export const lastPeriod = (period: "Tuần" | "Tháng", value: number | null | undefined) =>
  value == null ? null : `${period} trước: ${number.format(value)}`;

/** So với tháng trước, theo điểm phần trăm; thiếu một trong hai tháng thì không so. */
export function rateChange(trend: Dashboard["trend"]): string | null {
  const now = trend.at(-1)?.ratePercent;
  const before = trend.at(-2)?.ratePercent;
  if (now == null || before == null) return null;
  const change = Math.round((now - before) * 10) / 10;
  if (change === 0) return "Bằng tháng trước";
  return `${change > 0 ? "Tăng" : "Giảm"} ${number.format(Math.abs(change))} điểm so với tháng trước`;
}
