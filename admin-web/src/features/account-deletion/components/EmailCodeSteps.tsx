"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { isConnectionError } from "@/lib/http";
import { Banner, Button, Input, OtpInput } from "@/components/ui";
import {
  deletionMsg,
  errorMessageOf,
  errorTitleOf,
  hasCode,
} from "@/features/account-deletion/messages";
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

interface EmailCodeStepsProps<T> {
  title: string;
  /** Nội dung giải thích phía trên ô email. */
  intro: React.ReactNode;
  /** Nằm giữa ô email và nút gửi, vd ô tích xác nhận. */
  consent?: React.ReactNode;
  canSend?: boolean;
  /** Các lối đi khác, dưới nút gửi. */
  footer: React.ReactNode;
  sendCode: (email: string) => Promise<{ ttlMinutes: number; resendAfterSeconds: number }>;
  verifyCode: (email: string, code: string) => Promise<T>;
  onVerified: (result: T, email: string) => void;
}

/** Hai bước đầu dùng chung ở ADM-24: nhập email rồi nhập mã 6 số (AC-01, V-01, V-02, E1, E3). */
export function EmailCodeSteps<T>({
  title,
  intro,
  consent,
  canSend = true,
  footer,
  sendCode,
  verifyCode,
  onVerified,
}: EmailCodeStepsProps<T>) {
  const [sent, setSent] = useState<{ email: string; ttlMinutes: number }>();
  const [resendIn, setResendIn] = useState(0);
  const [code, setCode] = useState("");
  const form = useForm<Values>({ resolver: zodResolver(schema), defaultValues: { email: "" } });

  useEffect(() => {
    if (resendIn <= 0) return;
    const timer = setTimeout(() => setResendIn(resendIn - 1), 1000);
    return () => clearTimeout(timer);
  }, [resendIn]);

  const send = useMutation({
    mutationFn: sendCode,
    meta: { connectionErrorOnly: true },
    onSuccess: ({ ttlMinutes, resendAfterSeconds }, email) => {
      setCode("");
      verify.reset();
      setResendIn(resendAfterSeconds);
      setSent({ email, ttlMinutes });
    },
  });

  const verify = useMutation({
    mutationFn: (v: { email: string; code: string }) => verifyCode(v.email, v.code),
    meta: { connectionErrorOnly: true },
    onSuccess: (result, { email }) => onVerified(result, email),
    onError: () => setCode(""),
  });

  if (sent) {
    const blocked = hasCode(verify.error, "accountLocked", "sessionExpired");
    const error = verify.error ?? send.error;
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>Nhập mã xác nhận</h1>
        <Banner tone="info">{deletionMsg("codeSent").body}</Banner>
        <p className={styles.text}>
          Kiểm tra hộp thư <strong>{sent.email}</strong>, cả mục thư rác. Mã 6 số có hiệu lực{" "}
          {sent.ttlMinutes} phút.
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
          onComplete={(value) => verify.mutate({ email: sent.email, code: value })}
          error={error && !blocked && !isConnectionError(error) ? errorMessageOf(error) : undefined}
          disabled={verify.isPending}
          autoFocus
        />
        <div className={styles.actions}>
          <Button
            variant="secondary"
            block
            disabled={resendIn > 0 || verify.isPending}
            loading={send.isPending}
            onClick={() => send.mutate(sent.email)}
          >
            {resendIn > 0 ? `Gửi lại mã sau ${resendIn} giây` : "Gửi lại mã"}
          </Button>
          <Button
            variant="ghost"
            block
            onClick={() => {
              send.reset();
              verify.reset();
              setSent(undefined);
            }}
          >
            Đổi email
          </Button>
        </div>
      </section>
    );
  }

  return (
    <section className={styles.card}>
      <h1 className={styles.title}>{title}</h1>
      {intro}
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
            (send.error && !isConnectionError(send.error) ? errorMessageOf(send.error) : undefined)
          }
          {...form.register("email", { onChange: () => send.error && send.reset() })}
        />
        {consent}
        <Button type="submit" block disabled={!canSend} loading={send.isPending}>
          Gửi mã xác nhận
        </Button>
        {footer}
      </form>
    </section>
  );
}
