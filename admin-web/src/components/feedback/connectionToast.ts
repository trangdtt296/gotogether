import { dismissToast, toast } from "@/components/ui";
import type { ErrorNotice } from "@/lib/query/query-client";
import { COMMON_MSG, msgButtons, requireMsg } from "@/lib/messages";

/**
 * Mọi màn ADM dùng cùng nội dung "Mất kết nối" (vd MSG-A01-05, MSG-A04-03) và "Hệ thống đang bận"
 * (vd MSG-A01-06).
 */
const MESSAGES = {
  network: requireMsg(COMMON_MSG.network),
  serverBusy: requireMsg(COMMON_MSG.serverBusy),
} as const;

const KEY = "connection";

/** Toast lỗi kết nối kèm "Thử lại", tự đóng như toast khác; không xếp chồng. */
export function connectionErrorToast(notice: ErrorNotice, onRetry: () => void) {
  toast({
    key: KEY,
    tone: "danger",
    ...notice,
    action: { label: msgButtons(MESSAGES.network)[0] ?? "", onClick: onRetry },
  });
}

/** Như trên, cho form tự xử lý lỗi (ADM-01). */
export function connectionToast(onRetry: () => void, kind: keyof typeof MESSAGES = "network") {
  const msg = MESSAGES[kind];
  connectionErrorToast(
    { title: msg.title ?? msg.body, description: msg.title ? msg.body : undefined },
    onRetry,
  );
}

export const dismissConnectionToast = () => dismissToast(KEY);
