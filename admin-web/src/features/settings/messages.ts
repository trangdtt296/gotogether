import { fillMsgParams, msgButtons, requireMsg, type MsgParams } from "@/lib/messages";

/** Mã MSG của ADM-22 (contracts/messages/msg-catalog.json). */
export const SETTINGS_MSG = {
  confirmSave: "MSG-A22-01",
  outOfRange: "MSG-A22-02",
  confirmMaintenance: "MSG-A22-03",
  saved: "MSG-A22-04",
} as const;

export const outOfRangeMsg = (min: number, max: number) =>
  fillMsgParams(requireMsg(SETTINGS_MSG.outOfRange).body, { min, max });

/** MSG xác nhận (popup): tiêu đề, nội dung, 2 nút [hủy, đồng ý]. */
export function settingsConfirm(key: "confirmSave" | "confirmMaintenance", params: MsgParams = {}) {
  const msg = requireMsg(SETTINGS_MSG[key]);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return { title: msg.title, body: fillMsgParams(msg.body, params), cancel, confirm };
}
