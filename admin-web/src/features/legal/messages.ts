import { fillMsgParams, requireMsg, type MsgParams } from "@/lib/messages";

/** Mã MSG của ADM-26 (contracts/messages/msg-catalog.json). */
export const LEGAL_MSG = {
  confirmPublish: "MSG-A26-01",
  contentRequired: "MSG-A26-02",
  effectiveInPast: "MSG-A26-03",
  effectiveBeforeLatest: "MSG-A26-04",
  published: "MSG-A26-05",
  confirmCancel: "MSG-A26-06",
  cannotCancel: "MSG-A26-07",
  cancelled: "MSG-A26-08",
  draftSaved: "MSG-A26-09",
  confirmDeleteDraft: "MSG-A26-10",
  draftDeleted: "MSG-A26-11",
  confirmLeave: "MSG-A26-12",
  /** Bảng đồng ý trong app (APP-03 A10), dùng cho bản xem trước. */
  consentSheet: "MSG-03-13",
} as const;

/** Nội dung một MSG ADM-26, điền tham số `{tên}`. */
export const legalMsg = (key: keyof typeof LEGAL_MSG, params: MsgParams = {}): string =>
  fillMsgParams(requireMsg(LEGAL_MSG[key]).body, params);

/** Tiêu đề MSG có tham số, vd MSG-A26-06 "Hủy lịch phiên bản {x}?". */
export const legalTitle = (title: string, params: MsgParams = {}): string =>
  fillMsgParams(title, params);

/** Phần điều kiện trong nội dung MSG-A26-01: `{Nếu bắt đồng ý lại: …}`. */
const RECONSENT_PART = /\{Nếu bắt đồng ý lại:\s*([\s\S]*)\}\s*$/;

/** MSG-A26-01: tiêu đề + nội dung; câu "Khoảng {n} người dùng…" chỉ có khi bắt đồng ý lại. */
export function confirmPublishMsg(p: {
  version: string;
  effectiveAt: string;
  requireReconsent: boolean;
  userCount: string;
}) {
  const msg = requireMsg(LEGAL_MSG.confirmPublish);
  const body = msg.body.replace(RECONSENT_PART, p.requireReconsent ? "$1" : "").trim();
  return {
    title: fillMsgParams(msg.title, { x: p.version }),
    body: fillMsgParams(body, { "thời điểm": p.effectiveAt, n: p.userCount }),
    buttons: msg.buttons.split(",").map((b) => b.trim()),
  };
}

/** MSG xác nhận (popup) của ADM-26: tiêu đề, nội dung đã điền tham số, 2 nút [hủy, đồng ý]. */
export function legalConfirm(
  key: "confirmCancel" | "confirmDeleteDraft" | "confirmLeave",
  params: MsgParams = {},
) {
  const msg = requireMsg(LEGAL_MSG[key]);
  const [cancel = "", confirm = ""] = msg.buttons.split(",").map((b) => b.trim());
  return {
    title: fillMsgParams(msg.title, params),
    body: fillMsgParams(msg.body, params),
    cancel,
    confirm,
  };
}
