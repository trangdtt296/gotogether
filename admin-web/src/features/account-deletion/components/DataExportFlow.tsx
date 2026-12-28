"use client";

import { useState } from "react";
import { Button } from "@/components/ui";
import { requestExport, sendExportCode } from "@/features/account-deletion/api";
import { deletionMsg } from "@/features/account-deletion/messages";
import { formatDay } from "@/lib/format";
import { EmailCodeSteps } from "./EmailCodeSteps";
import styles from "./delete-account.module.css";

/** ADM-24 A2: yêu cầu bản sao dữ liệu cá nhân, vào tab "Yêu cầu bản sao dữ liệu" của ADM-16. */
export function DataExportFlow({ onBack }: { onBack: () => void }) {
  const [dueAt, setDueAt] = useState<string>();
  const back = (
    <Button variant="ghost" block onClick={onBack}>
      Quay lại
    </Button>
  );

  if (dueAt) {
    const msg = deletionMsg("exportRequested", { ngày: formatDay(dueAt) });
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>{msg.title}</h1>
        <p className={styles.text} role="status">
          {msg.body}
        </p>
        {back}
      </section>
    );
  }

  return (
    <EmailCodeSteps
      title="Yêu cầu bản sao dữ liệu của tôi"
      intro={
        <>
          <p className={styles.text}>
            GoTogether gửi link tải tới email của tài khoản. Tài khoản của bạn vẫn dùng bình thường.
          </p>
          <div className={styles.facts}>
            <div>
              <h2>Tệp gồm</h2>
              <ul>
                <li>Hồ sơ và cách đăng nhập</li>
                <li>Nhóm, tem, đề xuất nhiệm vụ</li>
                <li>Các lần đồng ý điều khoản</li>
              </ul>
            </div>
            <div>
              <h2>Không gồm</h2>
              <ul>
                <li>Ảnh và thông tin của thành viên khác</li>
              </ul>
            </div>
          </div>
        </>
      }
      footer={back}
      sendCode={sendExportCode}
      verifyCode={requestExport}
      onVerified={(result) => setDueAt(result.dueAt)}
    />
  );
}
