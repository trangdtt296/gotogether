import type { Schema } from "@/lib/api/client";

export type Dashboard = Schema<"DashboardResponse">;

const number = new Intl.NumberFormat("vi-VN");
const rate = new Intl.NumberFormat("vi-VN", { minimumFractionDigits: 1, maximumFractionDigits: 1 });

export const formatNumber = (value: number) => number.format(value);

/** `42` → `42,0%`. */
export const formatRate = (value: number) => `${rate.format(value)}%`;

/** `2026-12` → `12/2026`. */
export const formatMonth = (month: string) => `${month.slice(5)}/${month.slice(0, 4)}`;

/** `2026-12-07` → `07/12`. */
export const formatDay = (date: string) => `${date.slice(8, 10)}/${date.slice(5, 7)}`;

/** So với tháng trước, theo điểm phần trăm; thiếu một trong hai tháng thì không so. */
export function rateChange(trend: Dashboard["trend"]): string | null {
  const now = trend.at(-1)?.ratePercent;
  const before = trend.at(-2)?.ratePercent;
  if (now == null || before == null) return null;
  const change = Math.round((now - before) * 10) / 10;
  if (change === 0) return "bằng tháng trước";
  return `${change > 0 ? "tăng" : "giảm"} ${number.format(Math.abs(change))} điểm so với tháng trước`;
}

/** So số nhóm của tuần cuối với tuần trước đó. */
export function weekChange(now: number, before: number | null | undefined): string | null {
  if (before == null) return null;
  const change = now - before;
  if (change === 0) return "Bằng tuần trước";
  return `${change > 0 ? "Tăng" : "Giảm"} ${number.format(Math.abs(change))} nhóm so với tuần trước`;
}
