"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { Badge, Banner, Button, Checkbox, Input, OtpInput } from "@/components/ui";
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
import styles from "./delete-account.module.css";

// V-01
const schema = z.object({
  email: z
    .string()
    .trim()
    .min(1, deletionMsg("emailRequired").body)
    .pipe(z.email(deletionMsg("emailInvalid").body)),
});
type Values = z.infer<typeof schema>;

type Step =
  | { name: "email" }
  | { name: "code"; email: string; ttlMinutes: number }
  | { name: "confirm"; email: string; token: string; summary: DeletionSummary }
  | { name: "pending"; purgeAfter: string }
  | { name: "done"; purgeAfter: string };

/** Luồng chính ADM-24: email → mã OTP → tóm tắt → chờ xóa 30 ngày. */
export function DeletionFlow({ photoLink }: { photoLink: React.ReactNode }) {
  const [step, setStep] = useState<Step>({ name: "email" });
  const [resendIn, setResendIn] = useState(0);
  const [understood, setUnderstood] = useState(false);
  const [code, setCode] = useState("");
  const form = useForm<Values>({ resolver: zodResolver(schema), defaultValues: { email: "" } });

  useEffect(() => {
    if (resendIn <= 0) return;
    const timer = setTimeout(() => setResendIn(resendIn - 1), 1000);
    return () => clearTimeout(timer);
  }, [resendIn]);

  const send = useMutation({
    mutationFn: sendDeletionCode,
    meta: { silentError: true },
    onSuccess: ({ ttlMinutes, resendAfterSeconds }, email) => {
      setCode("");
      verify.reset();
      setResendIn(resendAfterSeconds);
      setStep({ name: "code", email, ttlMinutes });
    },
  });

  const verify = useMutation({
    mutationFn: (v: { email: string; code: string }) => verifyDeletionCode(v.email, v.code),
    meta: { silentError: true },
    onSuccess: (summary, { email }) => {
      // E2
      if (summary.purgeAfter) setStep({ name: "pending", purgeAfter: summary.purgeAfter });
      else if (summary.token) setStep({ name: "confirm", email, token: summary.token, summary });
    },
    onError: () => setCode(""),
  });

  const confirm = useMutation({
    mutationFn: confirmDeletion,
    meta: { silentError: true },
    onSuccess: ({ purgeAfter }) => setStep({ name: "done", purgeAfter }),
  });

  const restart = () => {
    send.reset();
    verify.reset();
    confirm.reset();
    setCode("");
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
        {confirm.error && (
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

  if (step.name === "code") {
    const blocked = hasCode(verify.error, "accountLocked", "sessionExpired");
    const error = verify.error ?? send.error;
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>Nhập mã xác nhận</h1>
        <Banner tone="info">{deletionMsg("codeSent").body}</Banner>
        <p className={styles.text}>
          Kiểm tra hộp thư <strong>{step.email}</strong>, cả mục thư rác. Mã 6 số có hiệu lực{" "}
          {step.ttlMinutes} phút.
        </p>
        {blocked && (
          <Banner tone="danger" title={errorTitleOf(verify.error)}>
            {errorMessageOf(verify.error)}
          </Banner>
        )}
        <OtpInput
          label="Mã xác nhận"
          value={code}
          onChange={(value) => {
            setCode(value);
            if (value && verify.error) verify.reset();
          }}
          onComplete={(value) => verify.mutate({ email: step.email, code: value })}
          error={error && !blocked ? errorMessageOf(error) : undefined}
          disabled={verify.isPending}
          autoFocus
        />
        <div className={styles.actions}>
          <Button
            variant="secondary"
            block
            disabled={resendIn > 0 || verify.isPending}
            loading={send.isPending}
            onClick={() => send.mutate(step.email)}
          >
            {resendIn > 0 ? `Gửi lại mã sau ${resendIn} giây` : "Gửi lại mã"}
          </Button>
          <Button variant="ghost" block onClick={restart}>
            Đổi email
          </Button>
        </div>
      </section>
    );
  }

  return (
    <section className={styles.card}>
      <h1 className={styles.title}>Yêu cầu xóa tài khoản và dữ liệu</h1>
      <p className={styles.text}>
        Bạn có thể xóa tài khoản GoTogether mà không cần mở app. Tài khoản chờ xóa trong 30 ngày.
        Đăng nhập app trong thời gian này để khôi phục.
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
              Ảnh chụp chung và tem của nhóm, để các thành viên khác vẫn xem được. Tên bạn hiện là
              “Người dùng đã rời đi”
            </li>
          </ul>
        </div>
      </div>
      <form
        className={styles.form}
        noValidate
        onSubmit={form.handleSubmit(({ email }) => send.mutate(email))}
      >
        <Input
          label="Email của tài khoản"
          type="email"
          autoComplete="email"
          maxLength={254}
          required
          error={
            form.formState.errors.email?.message ??
            (send.error ? errorMessageOf(send.error) : undefined)
          }
          {...form.register("email", { onChange: () => send.error && send.reset() })}
        />
        <Checkbox
          checked={understood}
          onCheckedChange={setUnderstood}
          label="Tôi hiểu tài khoản sẽ bị xóa sau 30 ngày"
        />
        <Button type="submit" block disabled={!understood} loading={send.isPending}>
          Gửi mã xác nhận
        </Button>
        {photoLink}
      </form>
    </section>
  );
}
