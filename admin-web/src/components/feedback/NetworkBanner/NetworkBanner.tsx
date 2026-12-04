"use client";

import { Banner, Button } from "@/components/ui";
import { COMMON_MSG, msgButtons, requireMsg } from "@/lib/messages";
import styles from "./NetworkBanner.module.css";

/** Mọi màn ADM dùng cùng nội dung "Mất kết nối" (vd MSG-A01-05, MSG-A04-03). */
const NETWORK_MSG = requireMsg(COMMON_MSG.network);

/** Banner "Mất kết nối" đầu trang, không khóa trang; bấm "Thử lại" để gọi lại các yêu cầu lỗi. */
export function NetworkBanner({ onRetry }: { onRetry: () => void }) {
  return (
    <div className={styles.sticky}>
      <Banner
        tone="danger"
        title={NETWORK_MSG.title}
        action={
          <Button variant="secondary" size="sm" onClick={onRetry}>
            {msgButtons(NETWORK_MSG)[0]}
          </Button>
        }
      >
        {NETWORK_MSG.body}
      </Banner>
    </div>
  );
}
