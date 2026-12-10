"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import Link from "next/link";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { NetworkBanner } from "@/components/feedback";
import { Banner, Button, Input, Logo, Skeleton } from "@/components/ui";
import { ApiError, NetworkError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { checkPasswordLink, resetPassword } from "@/features/auth/api";
import {
  newPasswordSchema,
  PASSWORD_MAX_LENGTH,
  PASSWORD_RULE_HINT,
} from "@/features/auth/password-rule";
import { AUTH_MSG, authMsg } from "@/features/auth/messages";
import styles from "./auth.module.css";

const schema = z
  .object({
    newPassword: newPasswordSchema,
    confirmPassword: z.string().min(1, authMsg("confirmMismatch")),
  })
  .refine((v) => v.newPassword === v.confirmPassword, {
    path: ["confirmPassword"],
    message: authMsg("confirmMismatch"), // MSG-A01-15
  });
type Values = z.infer<typeof schema>;

const EXPIRED_MSG = requireMsg(AUTH_MSG.linkExpired);
/** Chữ giao diện cho link mời hết hạn (MSG-A01-11 chỉ nói chung "yêu cầu link mới"). */
const INVITE_EXPIRED_BODY =
  "Link mời đã hết hạn hoặc đã được dùng. Hãy nhờ Quản trị viên gửi lại lời mời.";
const SET_MSG = requireMsg(AUTH_MSG.passwordSet);

/**
 * ADM-01 A1 (link quên mật khẩu) và A2 (link mời của ADM-23): đặt mật khẩu mới theo BR-02. Xong thì
 * mọi phiên cũ bị đăng xuất, người dùng đăng nhập lại.
 */
export function ResetPasswordForm({ token }: { token: string | null }) {
  const [done, setDone] = useState(false);
  // Thiếu mã trong link cũng coi như link hết hạn (MSG-A01-11)
  const [linkExpired, setLinkExpired] = useState(!token);
  // Đang kiểm tra link: chưa hiện form, tránh nháy form rồi đổi sang cảnh báo
  const [checking, setChecking] = useState(Boolean(token));
  // Link mời (ADM-23): hết hạn thì nhờ Quản trị gửi lại, không có "Gửi link mới" (quên mật khẩu)
  const [invite, setInvite] = useState(false);
  const [connection, setConnection] = useState<"network" | "serverBusy" | null>(null);
  // Báo ngay khi mở link đã hết hạn / đã dùng; lỗi mạng thì bỏ qua, lúc lưu sẽ kiểm tra lại
  useEffect(() => {
    if (!token) return;
    checkPasswordLink(token)
      .then((check) => {
        setInvite(check.invite);
        if (!check.valid) setLinkExpired(true);
      })
      .catch(() => undefined)
      .finally(() => setChecking(false));
  }, [token]);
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
      // MSG-A01-11: link hết hạn / đã dùng; còn lại (MSG-A01-14…) dưới ô mật khẩu mới
      if (error.code === AUTH_MSG.linkExpired) {
        setLinkExpired(true);
        // Biết đó là link mời hay link quên mật khẩu để nói đúng việc cần làm tiếp
        if (token)
          void checkPasswordLink(token).then(
            (c) => setInvite(c.invite),
            () => undefined,
          );
      } else form.setError("newPassword", { message: error.displayMessage });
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
            {!done && !linkExpired && !checking && (
              <p className={styles.muted}>Mật khẩu dùng để đăng nhập trang quản trị GoTogether.</p>
            )}
          </div>

          {checking ? (
            <div className={styles.form} aria-busy>
              <Skeleton width="100%" height={44} />
              <Skeleton width="100%" height={44} />
            </div>
          ) : done ? (
            <div className={styles.form}>
              <Banner tone="success">{SET_MSG.body}</Banner>
              <Link href="/login" className={styles.link}>
                {SET_MSG.buttons}
              </Link>
            </div>
          ) : linkExpired ? (
            <div className={styles.form}>
              <Banner tone="warning" title={EXPIRED_MSG.title}>
                {invite ? INVITE_EXPIRED_BODY : EXPIRED_MSG.body}
              </Banner>
              <Link href={invite ? "/login" : "/forgot-password"} className={styles.link}>
                {invite ? "Về trang đăng nhập" : EXPIRED_MSG.buttons}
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
