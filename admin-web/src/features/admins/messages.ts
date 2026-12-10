import { msgButtons, requireMsg } from "@/lib/messages";

/** Mã MSG của ADM-23 (contracts/messages/msg-catalog.json). */
export const ADMIN_MSG = {
  emailTaken: "MSG-A23-01",
  needScope: "MSG-A23-02",
  lastAdmin: "MSG-A23-03",
} as const;

/** MSG-A23-03: popup, một nút "Đã hiểu". */
export function lastAdminPopup() {
  const msg = requireMsg(ADMIN_MSG.lastAdmin);
  return { title: msg.title, body: msg.body, close: msgButtons(msg)[0] ?? "Đã hiểu" };
}
