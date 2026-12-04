import type { Schema } from "@/lib/api/client";

/**
 * Kết quả một bước đăng nhập mà BFF trả cho trình duyệt (ADM-01). Không có access token (giữ trong
 * cookie HttpOnly) và không có vé 2 bước (giữ trong cookie HttpOnly riêng).
 */
export interface LoginStep {
  step: Schema<"AdminLoginResponse">["step"];
  /** A2: khóa 2 bước để nhập tay và địa chỉ otpauth:// cho mã QR (chỉ khi cài lần đầu). */
  totpSecret?: string | null;
  totpUri?: string | null;
  /** Vai trò khi đã đăng nhập xong, để chuyển màn mặc định (BR-06). */
  role?: Schema<"AdminLoginResponse">["role"];
}
