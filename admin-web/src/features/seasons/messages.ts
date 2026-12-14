import { fillMsgParams, msgButtons, requireMsg, type MsgParams } from "@/lib/messages";

/** Mã MSG của ADM-19 (contracts/messages/msg-catalog.json). */
export const SEASON_MSG = {
  invalidStartDate: "MSG-A19-01",
  confirmFinalize: "MSG-A19-02",
  confirmPoster: "MSG-A19-03",
  confirmDelete: "MSG-A19-04",
  finalized: "MSG-A19-05",
  posterOpened: "MSG-A19-06",
  deleted: "MSG-A19-07",
  saved: "MSG-A19-08",
  confirmPublish: "MSG-A19-09",
  confirmLatePublish: "MSG-A19-10",
  published: "MSG-A19-11",
  confirmCancel: "MSG-A19-12",
  cancelled: "MSG-A19-13",
} as const;

/** Hộp xác nhận (MSG-A19-02 tới 04): tiêu đề, nội dung, 2 nút [hủy, đồng ý]. */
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

/** MSG-A19-02. Tiêu đề đã có chữ "mùa" nên bỏ chữ "Mùa" đầu tên để không lặp. */
const shortName = (seasonName: string) => seasonName.replace(/^mùa\s+/i, "");

export const finalizeConfirm = (name: string) =>
  confirmOf(SEASON_MSG.confirmFinalize, { x: shortName(name) });

export const posterConfirm = (name: string) =>
  confirmOf(SEASON_MSG.confirmPoster, { x: shortName(name) });

export const deleteConfirm = (name: string, weeks: number) =>
  confirmOf(SEASON_MSG.confirmDelete, { x: name }, { n: weeks });

/** MSG-A19-09; đã qua ngày bắt đầu thì MSG-A19-10 (`startDate` dạng dd/MM/yyyy). */
export const publishConfirm = (name: string, startedOn: string | null) =>
  startedOn
    ? confirmOf(SEASON_MSG.confirmLatePublish, { x: name }, { d: startedOn })
    : confirmOf(SEASON_MSG.confirmPublish, { x: name });

/** MSG-A19-12. */
export const cancelConfirm = (name: string) => confirmOf(SEASON_MSG.confirmCancel, { x: name });

export const seasonToast = (
  code: "finalized" | "posterOpened" | "deleted" | "saved" | "published" | "cancelled",
  x: string,
) => fillMsgParams(requireMsg(SEASON_MSG[code]).body, { x });
