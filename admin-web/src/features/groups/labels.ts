import type { Schema } from "@/lib/api/client";

export type GroupDetail = Schema<"AdminGroupDetail">;

export const groupQueryKeys = {
  all: ["admin", "groups"] as const,
  detail: (id: number) => ["admin", "groups", id] as const,
};

export const GROUP_STATUS = {
  ACTIVE: { label: "Hoạt động", tone: "success" },
  DISSOLVED: { label: "Đã giải tán", tone: "neutral" },
} as const;

/** APP-12 BR-01; từ cấm và ký tự lạ do máy chủ kiểm tra (V-01). */
export const NAME_MAX = 30;

export const isNameLengthValid = (name: string) => {
  const length = [...name.trim()].length;
  return length >= 2 && length <= NAME_MAX;
};
