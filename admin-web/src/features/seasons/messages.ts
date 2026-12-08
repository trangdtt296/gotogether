import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";

/** Mã MSG của ADM-19 (contracts/messages/msg-catalog.json). */
export const SEASON_MSG = {
  invalidStartDate: "MSG-A19-01",
  confirmFinalize: "MSG-A19-02",
} as const;

export const invalidStartDateText = () => requireMsg(SEASON_MSG.invalidStartDate).body;

/** MSG-A19-02. Tiêu đề đã có chữ "mùa" nên bỏ chữ "Mùa" đầu tên để không lặp. */
export function finalizeConfirm(seasonName: string) {
  const msg = requireMsg(SEASON_MSG.confirmFinalize);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return {
    title: fillMsgParams(msg.title, { x: seasonName.replace(/^mùa\s+/i, "") }),
    body: msg.body,
    cancel,
    confirm,
  };
}
