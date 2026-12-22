import { fillMsgParams, requireMsg } from "@/lib/messages";
import type { PlaceCheck } from "./draft";

/** Mã MSG của ADM-05 (contracts/messages/msg-catalog.json). */
export const SCHEDULE_MSG = {
  wrongSlot: "MSG-A05-01",
  duplicate: "MSG-A05-03",
  locked: "MSG-A05-04",
  missing: "MSG-A05-05",
  offline: "MSG-A05-06",
  secret: "MSG-A05-07",
  confirmFill: "MSG-A05-08",
} as const;

/** Chữ toast khi thả sai (E1: MSG-A05-01, 03, 04). */
export function rejectMessage(check: Exclude<PlaceCheck, { ok: true }>) {
  const body = requireMsg(SCHEDULE_MSG[check.reason]).body;
  return check.reason === "duplicate" ? fillMsgParams(body, { x: check.weekNo }) : body;
}

/** MSG-A05-05 cho một ô còn trống. */
export const missingMessage = (weekNo: number, city: string, difficulty: string) =>
  fillMsgParams(requireMsg(SCHEDULE_MSG.missing).body, {
    x: weekNo,
    "thành phố": city,
    "độ khó": difficulty,
  });

/** MSG-A05-07: chỗ Bí mật khóa ở MVP. */
export const secretMessage = () => requireMsg(SCHEDULE_MSG.secret).body;
