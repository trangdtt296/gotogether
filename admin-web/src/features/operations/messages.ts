import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";
import type { DueData } from "@/features/operations/types";

/** Mã MSG của “Dọn dữ liệu đến hạn” (ADM-22, QĐ-82). */
export const OPERATIONS_MSG = {
  confirmClean: "MSG-A22-09",
  cleaned: "MSG-A22-10",
} as const;

const params = (d: DueData) => ({
  a: d.accounts,
  b: d.logs,
  c: d.checkinLocations,
  d: d.notifications,
});

/** MSG-A22-09: tiêu đề, nội dung theo số đến hạn, 2 nút [hủy, đồng ý]. */
export function cleanConfirm(due: DueData) {
  const msg = requireMsg(OPERATIONS_MSG.confirmClean);
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return { title: msg.title, body: fillMsgParams(msg.body, params(due)), cancel, confirm };
}

/** MSG-A22-10 sau khi dọn. */
export const cleanedToast = (done: DueData) =>
  fillMsgParams(requireMsg(OPERATIONS_MSG.cleaned).body, params(done));
