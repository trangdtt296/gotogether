"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { isConnectionError } from "@/lib/http";
import { Badge, Banner, Button, Checkbox } from "@/components/ui";
import {
  confirmDeletion,
  sendDeletionCode,
  verifyDeletionCode,
  type DeletionSummary,
} from "@/features/account-deletion/api";
import {
  deletionMsg,
  errorMessageOf,
  errorTitleOf,
  hasCode,
} from "@/features/account-deletion/messages";
import { formatDay } from "@/lib/format";
import { EmailCodeSteps } from "./EmailCodeSteps";
import styles from "./delete-account.module.css";

type Step =
  | { name: "email" }
  | { name: "confirm"; email: string; token: string; summary: DeletionSummary }
  | { name: "pending"; purgeAfter: string }
  | { name: "done"; purgeAfter: string };

/** Luồng chính ADM-24: email → mã OTP → tóm tắt → chờ xóa 30 ngày. */
export function DeletionFlow({ footer }: { footer: React.ReactNode }) {
  const [step, setStep] = useState<Step>({ name: "email" });
  const [understood, setUnderstood] = useState(false);

  const confirm = useMutation({
    mutationFn: confirmDeletion,
    meta: { connectionErrorOnly: true },
    onSuccess: ({ purgeAfter }) => setStep({ name: "done", purgeAfter }),
  });

  const restart = () => {
    confirm.reset();
    setStep({ name: "email" });
  };

  if (step.name === "done" || step.name === "pending") {
    const msg = deletionMsg(step.name === "done" ? "requested" : "pending", {
      ngày: formatDay(step.purgeAfter),
    });
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>{msg.title}</h1>
        <p className={styles.text} role="status">
          {msg.body}
        </p>
      </section>
    );
  }

  if (step.name === "confirm") {
    const { summary } = step;
    const leads = summary.groups.some((g) => g.leader);
    const expired = hasCode(confirm.error, "sessionExpired");
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>Kiểm tra lại trước khi xóa</h1>
        <dl className={styles.summary}>
          <dt>Tài khoản</dt>
          <dd>{summary.username ? `@${summary.username}` : step.email}</dd>
          <dt>Nhóm</dt>
          <dd>
            {summary.groups.length === 0
              ? "Chưa vào nhóm nào"
              : summary.groups.map((g) => (
                  <span key={g.name} className={styles.group}>
                    {g.name}
                    {g.leader && <Badge tone="info">Trưởng nhóm</Badge>}
                  </span>
                ))}
          </dd>
        </dl>
        {leads && (
          <p className={styles.text}>
            Quyền trưởng nhóm chuyển ngay cho thành viên vào nhóm sớm nhất. Khôi phục tài khoản
            không lấy lại được quyền này.
          </p>
        )}
        {confirm.error && !isConnectionError(confirm.error) && (
          <Banner tone="danger" title={errorTitleOf(confirm.error)}>
            {errorMessageOf(confirm.error)}
          </Banner>
        )}
        <div className={styles.actions}>
          {expired ? (
            <Button block onClick={restart}>
              {deletionMsg("sessionExpired").buttons}
            </Button>
          ) : (
            <Button
              variant="destructive"
              block
              loading={confirm.isPending}
              onClick={() => confirm.mutate(step.token)}
            >
              Xác nhận xóa
            </Button>
          )}
          <Button variant="ghost" block disabled={confirm.isPending} onClick={restart}>
            Không xóa nữa
          </Button>
        </div>
      </section>
    );
  }

  return (
    <EmailCodeSteps
      title="Yêu cầu xóa tài khoản và dữ liệu"
      intro={
        <>
          <p className={styles.text}>
            Bạn có thể xóa tài khoản GoTogether mà không cần mở app. Tài khoản chờ xóa trong 30
            ngày. Đăng nhập app trong thời gian này để khôi phục.
          </p>
          {/* STT 1: APP-42 BR-03, NFR-06 */}
          <div className={styles.facts}>
            <div>
              <h2>Bị xóa vĩnh viễn sau 30 ngày</h2>
              <ul>
                <li>Tên hiển thị, tên đăng nhập, email, mật khẩu</li>
                <li>Ngày sinh, giới tính, ảnh đại diện</li>
                <li>Lịch sử vị trí check-in</li>
              </ul>
            </div>
            <div>
              <h2>Được giữ lại</h2>
              <ul>
                <li>
                  Ảnh chụp chung và tem của nhóm, để các thành viên khác vẫn xem được. Tên bạn hiện
                  là “Người dùng đã rời đi”
                </li>
              </ul>
            </div>
          </div>
        </>
      }
      consent={
        <Checkbox
          checked={understood}
          onCheckedChange={setUnderstood}
          label="Tôi hiểu tài khoản sẽ bị xóa sau 30 ngày"
        />
      }
      canSend={understood}
      footer={footer}
      sendCode={sendDeletionCode}
      verifyCode={verifyDeletionCode}
      onVerified={(summary, email) => {
        // E2
        if (summary.purgeAfter) setStep({ name: "pending", purgeAfter: summary.purgeAfter });
        else if (summary.token) setStep({ name: "confirm", email, token: summary.token, summary });
      }}
    />
  );
}
