import { fillMsgParams, msgButtons, requireMsg, type MsgParams } from "@/lib/messages";

/** Mã MSG của ADM-18 (contracts/messages/msg-catalog.json). */
export const CITY_MSG = {
  confirmSaveBoundary: "MSG-A18-01",
  invalidBoundary: "MSG-A18-02",
  invalidName: "MSG-A18-04",
  invalidCode: "MSG-A18-05",
  activateWithoutBoundary: "MSG-A18-06",
  confirmDelete: "MSG-A18-07",
  cannotDelete: "MSG-A18-08",
  saved: "MSG-A18-09",
  deleted: "MSG-A18-10",
  confirmDiscard: "MSG-A18-11",
  invalidFile: "MSG-A18-12",
} as const;

/** Nội dung một MSG ADM-18, điền tham số `{tên}`. */
export const cityMsg = (key: keyof typeof CITY_MSG, params: MsgParams = {}): string =>
  fillMsgParams(requireMsg(CITY_MSG[key]).body, params);

/** MSG xác nhận (popup): tiêu đề, nội dung đã điền tham số, 2 nút [hủy, đồng ý]. */
export function cityConfirm(
  key: "confirmSaveBoundary" | "confirmDelete" | "confirmDiscard",
  params: MsgParams = {},
) {
  const msg = requireMsg(CITY_MSG[key]);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return {
    title: fillMsgParams(msg.title, params),
    body: fillMsgParams(msg.body, params),
    cancel,
    confirm,
  };
}
