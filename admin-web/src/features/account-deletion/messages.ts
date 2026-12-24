import { ApiError, errorMessageOf } from "@/lib/http";
import { fillMsgParams, requireMsg, type MsgInfo, type MsgParams } from "@/lib/messages";

/** Mã MSG dùng ở ADM-24 (contracts/messages/msg-catalog.json). */
export const DELETION_MSG = {
  emailRequired: "MSG-48-01",
  emailInvalid: "MSG-48-02",
  codeSent: "MSG-A24-01",
  requested: "MSG-A24-02",
  sessionExpired: "MSG-A24-03",
  removalSent: "MSG-A24-04",
  pending: "MSG-A24-06",
  exportRequested: "MSG-A24-07",
  exportLinkExpired: "MSG-A24-08",
  accountLocked: "MSG-01-05",
  photoInvalid: "MSG-43-05",
  descriptionShort: "MSG-43-07",
  descriptionLong: "MSG-43-08",
} as const;

export function deletionMsg(key: keyof typeof DELETION_MSG, params: MsgParams = {}): MsgInfo {
  const msg = requireMsg(DELETION_MSG[key]);
  return { ...msg, body: fillMsgParams(msg.body, params) };
}

export const hasCode = (error: unknown, ...keys: (keyof typeof DELETION_MSG)[]) =>
  error instanceof ApiError && keys.some((k) => DELETION_MSG[k] === error.code);

/** Lỗi ở đầu khung: mã MSG có tiêu đề thì hiện cả tiêu đề. */
export const errorTitleOf = (error: unknown) =>
  error instanceof ApiError ? error.msg?.title || undefined : undefined;

export { errorMessageOf };
