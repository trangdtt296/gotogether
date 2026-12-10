import type { Schema } from "@/lib/api/client";
import type { Tone } from "@/components/ui";
import type { AdminRole } from "@/lib/auth/permissions";

export type AdminAccount = Schema<"AdminAccountResponse">;

export const adminAccountKeys = {
  list: ["admin", "accounts"] as const,
};

/** Quyết định 10/12/2026: MVP chỉ cho chọn 3 vai trò (Tài trợ, Nhân viên quán, Nhân viên soát vé để sau). */
export const MVP_ROLES: AdminRole[] = ["ADMIN", "CONTENT", "MODERATOR"];

export const ACCOUNT_STATUS: Record<AdminAccount["status"], { label: string; tone: Tone }> = {
  INVITED: { label: "Đã mời", tone: "info" },
  ACTIVE: { label: "Hoạt động", tone: "success" },
  LOCKED: { label: "Đã khóa", tone: "danger" },
  DISABLED: { label: "Vô hiệu", tone: "neutral" },
};

/** Email tối đa 100 ký tự (QĐ-73), tên tối đa 100. */
export const EMAIL_MAX = 100;
export const FULL_NAME_MAX = 100;
