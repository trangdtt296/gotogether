import { dismissToast, toast } from "@/components/ui";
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

/** Toast lỗi kết nối kèm "Thử lại", giữ tới khi người dùng bấm hoặc đóng; không xếp chồng. */
export function connectionToast(onRetry: () => void, kind: keyof typeof MESSAGES = "network") {
  const msg = MESSAGES[kind];
  toast({
    key: KEY,
    tone: "danger",
    title: msg.title ?? msg.body,
    description: msg.title ? msg.body : undefined,
    duration: Infinity,
    action: { label: msgButtons(msg)[0] ?? "", onClick: onRetry },
  });
}

export const dismissConnectionToast = () => dismissToast(KEY);
