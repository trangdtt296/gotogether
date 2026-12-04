import { z } from "zod";
import { authMsg } from "@/features/auth/messages";

/** BR-02 (QĐ-70): mọi ô mật khẩu quản trị nhận tối đa 20 ký tự. */
export const PASSWORD_MAX_LENGTH = 20;

/** BR-02: hướng dẫn quy tắc mật khẩu dưới ô mật khẩu mới (cùng nội dung MSG-A01-14). */
export const PASSWORD_RULE_HINT = authMsg("passwordRule");

/**
 * BR-02 của ADM-01 (cùng quy tắc BR-04 của APP-52, QĐ-70): 8–20 ký tự, ít nhất 1 chữ hoa, 1 chữ
 * thường, 1 chữ số, 1 ký tự đặc biệt (không phải chữ cái / chữ số; chữ có dấu tính là chữ cái),
 * không dấu cách. Chỉ để trải nghiệm tốt hơn, máy chủ kiểm tra lại.
 */
export function isValidAdminPassword(value: string): boolean {
  const chars = Array.from(value);
  if (chars.length < 8 || chars.length > PASSWORD_MAX_LENGTH) return false;
  if (/\s/u.test(value)) return false;
  return (
    /\p{Lu}/u.test(value) &&
    /\p{Ll}/u.test(value) &&
    /\p{Nd}/u.test(value) &&
    /[^\p{L}\p{N}]/u.test(value)
  );
}

export const newPasswordSchema = z
  .string()
  .min(1, authMsg("passwordRequired")) // MSG-A01-09
  .refine(isValidAdminPassword, authMsg("passwordRule")); // MSG-A01-14
