import { fillMsgParams, msgButtons, requireMsg, type MsgParams } from "@/lib/messages";

/** Mã MSG của ADM-19 (contracts/messages/msg-catalog.json). */
export const SEASON_MSG = {
  invalidStartDate: "MSG-A19-01",
  confirmCancel: "MSG-A19-12",
  confirmCancelDraft: "MSG-A19-14",
  saved: "MSG-A19-08",
  cancelled: "MSG-A19-13",
} as const;

/** Hộp xác nhận: tiêu đề, nội dung, 2 nút [hủy, đồng ý]. */
function confirmOf(code: string, title: MsgParams, body: MsgParams = {}) {
  const msg = requireMsg(code);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return {
    title: fillMsgParams(msg.title, title),
    body: fillMsgParams(msg.body, body),
    cancel,
    confirm,
  };
}

/** MSG-A19-12 (Sắp diễn ra), MSG-A19-14 (Nháp). */
export const cancelConfirm = (name: string, draft: boolean) =>
  confirmOf(draft ? SEASON_MSG.confirmCancelDraft : SEASON_MSG.confirmCancel, { x: name });

export const seasonToast = (code: "saved" | "cancelled", x: string) =>
  fillMsgParams(requireMsg(SEASON_MSG[code]).body, { x });
