import { MSG_CATALOG, type MsgInfo } from "./messages.generated";

export type { MsgInfo };

/** Giá trị cho chỗ trống `{tên}` trong nội dung MSG, backend trả trong `params` (QĐ-47). */
export type MsgParams = Record<string, string | number>;

/** Tra thông báo theo mã MSG (danh mục sinh từ contracts/messages). */
export function getMsg(code: string): MsgInfo | undefined {
  return MSG_CATALOG[code];
}

/** Thay `{tên}` trong nội dung MSG bằng giá trị tham số; không ghi cứng con số. */
export function fillMsgParams(body: string, params: MsgParams): string {
  return Object.entries(params).reduce(
    (text, [name, value]) => text.split(`{${name}}`).join(String(value)),
    body,
  );
}
