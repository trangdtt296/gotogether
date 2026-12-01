import { MSG_CATALOG, type MsgInfo } from "./messages.generated";

export type { MsgInfo };

/** Tra thông báo theo mã MSG (danh mục sinh từ contracts/messages). */
export function getMsg(code: string): MsgInfo | undefined {
  return MSG_CATALOG[code];
}
