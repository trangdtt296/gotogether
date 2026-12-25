"use client";

import { useEffect } from "react";
import { LoadError } from "@/components/data";
import { connectionToast, dismissConnectionToast } from "@/components/feedback";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { waitForServer } from "@/lib/query/wait-for-server";
import { SERVER_UNAVAILABLE } from "@/lib/server-unavailable";
import styles from "./error.module.css";

// Tải lại cả trang: lỗi nằm ở phần dựng tại server (đọc phiên), reset() không gọi lại phần đó
const reload = () => window.location.reload();

/** Trang không dựng được. Máy chủ đang khởi động thì tự tải lại khi máy chủ chạy. */
export default function ErrorPage({ error }: { error: Error & { digest?: string } }) {
  const starting = error.digest === SERVER_UNAVAILABLE;
  useEffect(() => {
    let active = true;
    connectionToast(reload, "serverBusy");
    if (starting) void waitForServer().then((up) => up && active && reload());
    return () => {
      active = false;
      dismissConnectionToast();
    };
  }, [starting]);

  return (
    <main className={styles.page}>
      <LoadError message={requireMsg(COMMON_MSG.serverBusy).body} onRetry={reload} />
    </main>
  );
}
