"use client";

import { Button } from "@/components/ui";
import { getMsg } from "@/lib/messages";
import styles from "./NetworkBanner.module.css";

/** Mọi màn ADM dùng cùng nội dung "Mất kết nối" (vd MSG-A01-05, MSG-A04-03); lấy từ danh mục MSG. */
const NETWORK_MSG = getMsg("MSG-A01-05");

/** Banner "Mất kết nối" đầu trang, không khóa trang; bấm "Thử lại" để gọi lại các yêu cầu lỗi. */
export function NetworkBanner({ onRetry }: { onRetry: () => void }) {
  return (
    <div role="alert" className={styles.banner}>
      <div className={styles.text}>
        <strong>{NETWORK_MSG?.title ?? "Mất kết nối"}</strong>
        <span>{NETWORK_MSG?.body}</span>
      </div>
      <Button variant="secondary" onClick={onRetry}>
        {NETWORK_MSG?.buttons || "Thử lại"}
      </Button>
    </div>
  );
}
