"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import Link from "next/link";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { NetworkBanner } from "@/components/feedback";
import { Banner, Button, Input, Logo } from "@/components/ui";
import { ApiError, NetworkError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { requestPasswordReset } from "@/features/auth/api";
import { AUTH_MSG, authMsg } from "@/features/auth/messages";
import styles from "./auth.module.css";

/** A1: luôn báo cùng một câu, không lộ email có tài khoản hay không. */
const MSG_RESET_SENT = AUTH_MSG.resetSent;

const schema = z.object({
  email: z
    .string()
    .trim()
    .min(1, authMsg("emailRequired")) // MSG-A01-08
    .max(100)
    .pipe(z.email(authMsg("emailInvalid"))), // MSG-A01-10,
});
type Values = z.infer<typeof schema>;

/** ADM-01 A1 (AC-02): nhập email để nhận link đặt lại mật khẩu (hạn 30 phút, dùng 1 lần). */
export function ForgotPasswordForm() {
  const [sent, setSent] = useState(false);
  const [connection, setConnection] = useState<"network" | "serverBusy" | null>(null);
  const form = useForm<Values>({ resolver: zodResolver(schema), defaultValues: { email: "" } });

  const request = useMutation({
    mutationFn: (v: Values) => requestPasswordReset(v.email.trim()),
    meta: { silentError: true },
    onSuccess: () => {
      setConnection(null);
      setSent(true);
    },
    onError: (error) => {
      if (error instanceof NetworkError) return setConnection("network");
      if (!(error instanceof ApiError) || error.status >= 500) return setConnection("serverBusy");
      form.setError("email", { message: error.displayMessage });
    },
  });
  const submit = form.handleSubmit((v) => request.mutate(v));

  return (
    <>
      {connection && (
        <NetworkBanner
          kind={connection}
          onRetry={() => {
            setConnection(null);
            void submit();
          }}
        />
      )}
      <div className={styles.page}>
        <div className={styles.card}>
          <Logo size={40} suffix="Admin" />
          <form className={styles.form} noValidate onSubmit={submit}>
            <div className={styles.heading}>
              <h1 className={styles.title}>Quên mật khẩu</h1>
              <p className={styles.muted}>
                Nhập email quản trị, hệ thống gửi link đặt lại mật khẩu (hạn 30 phút).
              </p>
            </div>
            {sent && <Banner tone="info">{requireMsg(MSG_RESET_SENT).body}</Banner>}
            <Input
              label="Email"
              type="email"
              autoComplete="username"
              maxLength={100}
              autoFocus
              required
              error={form.formState.errors.email?.message}
              {...form.register("email")}
            />
            <Button type="submit" block loading={request.isPending}>
              {sent ? "Gửi lại link" : "Gửi link đặt lại"}
            </Button>
            <Link href="/login" className={styles.link}>
              Quay lại đăng nhập
            </Link>
          </form>
        </div>
      </div>
    </>
  );
}
