"use client";

import { PageHeader } from "@/components/layout";
import { ComposeCard } from "./ComposeCard";
import { HistoryCard } from "./HistoryCard";
import styles from "./notifications.module.css";

/** ADM-21 Thông báo đẩy: soạn và gửi ngay, lịch sử gửi bên dưới. */
export function ManualPushScreen() {
  return (
    <>
      <PageHeader
        title="Thông báo đẩy"
        description="Gửi thông báo tới người chơi. Nhắc tuần mới và nhắc hạn cuối tuần do app tự nhắc, không cần gửi ở đây."
      />
      <div className={styles.stack}>
        <ComposeCard />
        <HistoryCard />
      </div>
    </>
  );
}
