import type { Schema } from "@/lib/api/client";

export type SystemParameters = Schema<"SystemParametersResponse">;
export type Parameter = Schema<"SystemParameterItem">;

export const settingsQueryKey = ["admin", "system-parameters"] as const;

/** Nhóm tham số của bảng; `APP_VERSION` nằm ở khối riêng (luồng chính bước 3). */
export const GROUP_LABELS: Record<string, string> = {
  AUTH: "Xác thực",
  MISSION: "Nhiệm vụ",
  GROUP: "Nhóm",
  COMMUNITY: "Cộng đồng",
  SYSTEM: "Hệ thống",
};

export const KEY = {
  maintenance: "app.maintenance.enabled",
  maintenanceEnd: "app.maintenance.end_at",
} as const;

export const PLATFORMS = [
  { id: "ios", label: "iOS", store: "App Store" },
  { id: "android", label: "Android", store: "Google Play" },
] as const;

/** Đơn vị theo hậu tố của khóa. */
export function unitOf(key: string): string {
  if (key.endsWith("_minutes") || key.endsWith(".minutes")) return "phút";
  if (key.endsWith("_seconds")) return "giây";
  if (key.endsWith("_days")) return "ngày";
  if (key.endsWith("_m")) return "m";
  return "";
}

/** Bỏ chú thích mã SRS, tên biến trong mô tả lưu ở database. */
export const labelOf = (description: string) =>
  description
    .replace(/\s*\([^)]*(APP|ADM|MSG)-[^)]*\)/g, "")
    .replace(/\s*\{[^}]*\}/g, "")
    .replace(/\s*\((m|ms|phút|giây|ngày)\)/g, "");

/** Danh sách từ nhập mỗi dòng một từ: chữ thường, bỏ trống và trùng (như máy chủ). */
export const parseWords = (text: string) =>
  [...new Set(text.split(/\r?\n/).map((w) => w.trim().toLowerCase()))].filter(Boolean).sort();
