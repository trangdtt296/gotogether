"use client";

import { Banner, Button } from "@/components/ui";
import { COMMON_MSG, msgButtons, requireMsg } from "@/lib/messages";
import styles from "./NetworkBanner.module.css";

/**
 * Mọi màn ADM dùng cùng nội dung "Mất kết nối" (vd MSG-A01-05, MSG-A04-03) và "Hệ thống đang bận"
 * (vd MSG-A01-06).
 */
const MESSAGES = {
  network: requireMsg(COMMON_MSG.network),
  serverBusy: requireMsg(COMMON_MSG.serverBusy),
} as const;

/**
 * Banner lỗi kết nối đầu trang, không khóa trang; bấm "Thử lại" để gọi lại yêu cầu lỗi.
 * `kind="network"`: không kết nối được (MSG-A01-05); `kind="serverBusy"`: máy chủ lỗi (MSG-A01-06).
 */
export function NetworkBanner({
  onRetry,
  kind = "network",
}: {
  onRetry: () => void;
  kind?: keyof typeof MESSAGES;
}) {
  const msg = MESSAGES[kind];
  return (
    <div className={styles.sticky}>
      <Banner
        tone="danger"
        title={msg.title}
        action={
          <Button variant="secondary" size="sm" onClick={onRetry}>
            {msgButtons(msg)[0]}
          </Button>
        }
      >
        {msg.body}
      </Banner>
    </div>
  );
}
