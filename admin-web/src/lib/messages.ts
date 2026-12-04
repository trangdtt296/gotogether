import { MSG_CATALOG, type MsgInfo } from "./messages.generated";

export type { MsgInfo };

/** Giá trị cho chỗ trống `{tên}` trong nội dung MSG, backend trả trong `params` (QĐ-47). */
export type MsgParams = Record<string, string | number>;

/** MSG dùng chung cho mọi màn ADM (các màn khác có mã riêng nhưng cùng nội dung). */
export const COMMON_MSG = {
  /** "Mất kết nối" – banner đầu trang. */
  network: "MSG-A01-05",
  /** "Hệ thống đang bận" – lỗi máy chủ 5xx không có mã riêng. */
  serverBusy: "MSG-A01-06",
} as const;

/** Tra thông báo theo mã MSG; không có thì trả `undefined` (dùng cho mã từ backend). */
export function getMsg(code: string): MsgInfo | undefined {
  return MSG_CATALOG[code];
}

/**
 * Tra thông báo mà code web ghi sẵn mã: thiếu mã là lỗi lập trình (đổi tên / xóa MSG trong
 * contracts) nên ném lỗi ngay, không âm thầm hiện chữ dự phòng.
 */
export function requireMsg(code: string): MsgInfo {
  const msg = MSG_CATALOG[code];
  if (!msg) throw new Error(`Không có ${code} trong contracts/messages/msg-catalog.json`);
  return msg;
}

/** Nhãn các nút của MSG theo thứ tự (cột "Nút" ghi cách nhau bằng dấu phẩy). */
export function msgButtons(msg: MsgInfo): string[] {
  return msg.buttons
    .split(",")
    .map((b) => b.trim())
    .filter(Boolean);
}

/** Thay `{tên}` trong nội dung MSG bằng giá trị tham số; không ghi cứng con số. */
export function fillMsgParams(body: string, params: MsgParams): string {
  return Object.entries(params).reduce(
    (text, [name, value]) => text.split(`{${name}}`).join(String(value)),
    body,
  );
}
