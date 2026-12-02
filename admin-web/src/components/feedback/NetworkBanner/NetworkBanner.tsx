"use client";

import { Banner, Button } from "@/components/ui";
import { getMsg } from "@/lib/messages";
import styles from "./NetworkBanner.module.css";

/** Mọi màn ADM dùng cùng nội dung "Mất kết nối" (vd MSG-A01-05, MSG-A04-03); lấy từ danh mục MSG. */
const NETWORK_MSG = getMsg("MSG-A01-05");

/** Banner "Mất kết nối" đầu trang, không khóa trang; bấm "Thử lại" để gọi lại các yêu cầu lỗi. */
export function NetworkBanner({ onRetry }: { onRetry: () => void }) {
  return (
    <div className={styles.sticky}>
      <Banner
        tone="danger"
        title={NETWORK_MSG?.title ?? "Mất kết nối"}
        action={
          <Button variant="secondary" size="sm" onClick={onRetry}>
            {NETWORK_MSG?.buttons || "Thử lại"}
          </Button>
        }
      >
        {NETWORK_MSG?.body}
      </Banner>
    </div>
  );
}
