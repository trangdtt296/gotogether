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
import { resetPassword } from "@/features/auth/api";
import {
  newPasswordSchema,
  PASSWORD_MAX_LENGTH,
  PASSWORD_RULE_HINT,
} from "@/features/auth/password-rule";
import styles from "./auth.module.css";

const schema = z
  .object({
    newPassword: newPasswordSchema,
    confirmPassword: z.string().min(1, "Bạn nhập lại mật khẩu mới."),
  })
  .refine((v) => v.newPassword === v.confirmPassword, {
    path: ["confirmPassword"],
    message: "Mật khẩu nhập lại chưa khớp.",
  });
type Values = z.infer<typeof schema>;

/**
 * ADM-01 A1 (link quên mật khẩu) và A2 (link mời của ADM-23): đặt mật khẩu mới theo BR-02. Xong thì
 * mọi phiên cũ bị đăng xuất, người dùng đăng nhập lại.
 */
export function ResetPasswordForm({ token }: { token: string | null }) {
  const [done, setDone] = useState(false);
  const [linkError, setLinkError] = useState<string | null>(
    token ? null : "Link đặt mật khẩu không hợp lệ. Bạn yêu cầu link mới.",
  );
  const [connection, setConnection] = useState<"network" | "serverBusy" | null>(null);
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { newPassword: "", confirmPassword: "" },
  });

  const reset = useMutation({
    mutationFn: (v: Values) => resetPassword(token ?? "", v.newPassword),
    meta: { silentError: true },
    onSuccess: () => {
      setConnection(null);
      setDone(true);
    },
    onError: (error) => {
      if (error instanceof NetworkError) return setConnection("network");
      if (!(error instanceof ApiError) || error.status >= 500) return setConnection("serverBusy");
      setConnection(null);
      // 409: link hết hạn / đã dùng; 400: mật khẩu sai quy tắc
      if (error.status === 409) setLinkError(error.displayMessage ?? null);
      else form.setError("newPassword", { message: error.displayMessage });
    },
  });
  const submit = form.handleSubmit((v) => reset.mutate(v));
  const errors = form.formState.errors;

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
          <div className={styles.heading}>
            <h1 className={styles.title}>Đặt mật khẩu mới</h1>
            {!done && !linkError && (
              <p className={styles.muted}>Mật khẩu dùng để đăng nhập trang quản trị GoTogether.</p>
            )}
          </div>

          {done ? (
            <div className={styles.form}>
              <Banner tone="success">Đã đặt mật khẩu. Bạn đăng nhập bằng mật khẩu mới.</Banner>
              <Link href="/login" className={styles.link}>
                Đến trang đăng nhập
              </Link>
            </div>
          ) : linkError ? (
            <div className={styles.form}>
              <Banner tone="danger">{linkError}</Banner>
              <Link href="/forgot-password" className={styles.link}>
                Gửi link mới
              </Link>
            </div>
          ) : (
            <form className={styles.form} noValidate onSubmit={submit}>
              <Input
                label="Mật khẩu mới"
                type="password"
                autoComplete="new-password"
                maxLength={PASSWORD_MAX_LENGTH}
                autoFocus
                required
                hint={PASSWORD_RULE_HINT}
                error={errors.newPassword?.message}
                {...form.register("newPassword")}
              />
              <Input
                label="Nhập lại mật khẩu mới"
                type="password"
                autoComplete="new-password"
                maxLength={PASSWORD_MAX_LENGTH}
                required
                error={errors.confirmPassword?.message}
                {...form.register("confirmPassword")}
              />
              <Button type="submit" block loading={reset.isPending}>
                Lưu mật khẩu
              </Button>
            </form>
          )}
        </div>
      </div>
    </>
  );
}
