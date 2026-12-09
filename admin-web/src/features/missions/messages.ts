import { msgButtons, requireMsg } from "@/lib/messages";

/** Mã MSG của ADM-03 (contracts/messages/msg-catalog.json). */
export const MISSION_MSG = {
  confirmArchive: "MSG-A03-01",
  scheduled: "MSG-A03-02",
  offline: "MSG-A03-03",
  serverBusy: "MSG-A03-04",
  fieldError: "MSG-A04-01",
  outsideCity: "MSG-A04-02",
} as const;

/** MSG-A03-01: popup xác nhận lưu trữ. */
export function archiveConfirm() {
  const msg = requireMsg(MISSION_MSG.confirmArchive);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return { title: msg.title, body: msg.body, cancel, confirm };
}
