import type { Schema } from "@/lib/api/client";

export type UserDetail = Schema<"AdminUserDetail">;

export const userQueryKeys = {
  all: ["admin", "users"] as const,
  detail: (id: number) => ["admin", "users", id] as const,
};

/** Tab "Yêu cầu bản sao dữ liệu" (ADM-16 luồng chính 4). */
export const dataExportQueryKeys = { all: ["admin", "data-export-requests"] as const };

export const USER_STATUS = {
  ACTIVE: { label: "Đang hoạt động", tone: "success" },
  LOCKED: { label: "Bị khóa", tone: "danger" },
  PENDING_DELETION: { label: "Chờ xóa", tone: "warning" },
} as const;

export const GENDER_LABEL: Record<NonNullable<UserDetail["gender"]>, string> = {
  MALE: "Nam",
  FEMALE: "Nữ",
  OTHER: "Khác",
  UNDISCLOSED: "Không muốn tiết lộ",
};

export const LOGIN_METHOD_LABEL: Record<UserDetail["loginMethods"][number], string> = {
  PASSWORD: "Mật khẩu",
  GOOGLE: "Google",
  APPLE: "Apple",
};

/** Tên hiện ở tiêu đề hộp thoại: tên đăng nhập, chưa có thì tên hiển thị hoặc mã. */
export const userTitle = (u: Pick<UserDetail, "username" | "displayName" | "code">) =>
  u.username ?? u.displayName ?? u.code;

// ADM-16 V-01
export const REASON_MIN = 10;
export const REASON_MAX = 300;

export const isReasonValid = (reason: string) => {
  const length = [...reason.trim()].length;
  return length >= REASON_MIN && length <= REASON_MAX;
};
