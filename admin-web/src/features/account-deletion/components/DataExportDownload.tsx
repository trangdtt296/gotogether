"use client";

import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { isConnectionError } from "@/lib/http";
import { Banner, Button, Logo } from "@/components/ui";
import { downloadExport } from "@/features/account-deletion/api";
import { deletionMsg, errorMessageOf, hasCode } from "@/features/account-deletion/messages";
import styles from "./delete-account.module.css";

const FILE_NAME = "gotogether-data.html";

/** ADM-24 AC-03: trang mở từ link trong email. Mã nằm sau dấu # nên không gửi lên khi mở trang. */
export function DataExportDownload() {
  const router = useRouter();
  const download = useMutation({
    mutationFn: () => downloadExport(window.location.hash.slice(1)),
    meta: { connectionErrorOnly: true },
    onSuccess: (file) => {
      const url = URL.createObjectURL(file);
      const link = document.createElement("a");
      link.href = url;
      link.download = FILE_NAME;
      link.click();
      // Để trình duyệt kịp bắt đầu tải
      setTimeout(() => URL.revokeObjectURL(url), 10_000);
    },
  });
  const expired = hasCode(download.error, "exportLinkExpired");
  const msg = deletionMsg("exportLinkExpired");

  return (
    <main className={styles.page} data-brand="app">
      <header className={styles.brand}>
        <Logo size={32} />
      </header>
      <section className={styles.card}>
        <h1 className={styles.title}>{expired ? msg.title : "Bản sao dữ liệu của bạn"}</h1>
        <p className={styles.text} role={expired ? "alert" : undefined}>
          {expired
            ? msg.body
            : "Tệp có thông tin cá nhân của bạn. Đừng tải trên máy dùng chung và đừng gửi cho người khác."}
        </p>
        {download.error && !expired && !isConnectionError(download.error) && (
          <Banner tone="danger">{errorMessageOf(download.error)}</Banner>
        )}
        {download.isSuccess && (
          <p className={styles.text} role="status">
            Đã tải tệp <strong>{FILE_NAME}</strong>. Mở bằng trình duyệt để xem hoặc in.
          </p>
        )}
        <div className={styles.actions}>
          {expired ? (
            <Button block onClick={() => router.push("/delete-account?request=data")}>
              {msg.buttons}
            </Button>
          ) : (
            <Button block loading={download.isPending} onClick={() => download.mutate()}>
              {download.isSuccess ? "Tải lại" : "Tải tệp"}
            </Button>
          )}
        </div>
      </section>
    </main>
  );
}
