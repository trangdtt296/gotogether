import { requireMsg } from "@/lib/messages";

/** Mã MSG của ADM-01 dùng ở các trang đăng nhập / mật khẩu (contracts/messages/msg-catalog.json). */
export const AUTH_MSG = {
  wrongCredentials: "MSG-A01-01",
  tempLocked: "MSG-A01-02",
  accountLocked: "MSG-A01-03",
  resetSent: "MSG-A01-04",
  wrongCode: "MSG-A01-07",
  emailRequired: "MSG-A01-08",
  passwordRequired: "MSG-A01-09",
  emailInvalid: "MSG-A01-10",
  linkExpired: "MSG-A01-11",
  currentPasswordWrong: "MSG-A01-12",
  samePassword: "MSG-A01-13",
  passwordRule: "MSG-A01-14",
  confirmMismatch: "MSG-A01-15",
  passwordChanged: "MSG-A01-16",
  passwordSet: "MSG-A01-17",
} as const;

/** Nội dung của một MSG ADM-01 (dòng lỗi dưới ô). */
export const authMsg = (key: keyof typeof AUTH_MSG): string => requireMsg(AUTH_MSG[key]).body;
