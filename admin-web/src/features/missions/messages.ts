import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";

/** Mã MSG của ADM-03 (contracts/messages/msg-catalog.json). */
export const MISSION_MSG = {
  confirmArchive: "MSG-A03-01",
  scheduled: "MSG-A03-02",
  offline: "MSG-A03-03",
  serverBusy: "MSG-A03-04",
  fieldError: "MSG-A04-01",
  outsideCity: "MSG-A04-02",
  saved: "MSG-A04-05",
  archivedInfo: "MSG-A04-08",
  lockedInfo: "MSG-A04-09",
} as const;

/** MSG-A03-01: popup xác nhận lưu trữ. */
export function archiveConfirm() {
  const msg = requireMsg(MISSION_MSG.confirmArchive);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return { title: msg.title, body: msg.body, cancel, confirm };
}

/** Nội dung MSG của ADM-04 (đã điền tham số nếu có). */
export function missionMsg(key: "saved" | "archivedInfo" | "lockedInfo", params = {}) {
  return fillMsgParams(requireMsg(MISSION_MSG[key]).body, params);
}
