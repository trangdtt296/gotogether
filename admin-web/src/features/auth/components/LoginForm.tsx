"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useRef, useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { NetworkBanner } from "@/components/feedback";
import { Banner, Button, Input, Logo, OtpInput } from "@/components/ui";
import { safeNextPath } from "@/lib/auth/session-config";
import { ApiError, NetworkError } from "@/lib/http";
import { fillMsgParams, requireMsg } from "@/lib/messages";
import { DEFAULT_SCREEN_HREF } from "@/lib/navigation";
import { loginWithPassword, verifyTotp } from "@/features/auth/api";
import { PASSWORD_MAX_LENGTH } from "@/features/auth/password-rule";
import type { LoginStep } from "@/features/auth/types";
import { TotpSetupGuide } from "./TotpSetupGuide";
import { AUTH_MSG, authMsg } from "@/features/auth/messages";
import styles from "./auth.module.css";

const MSG_WRONG_CREDENTIALS = AUTH_MSG.wrongCredentials;
const MSG_TEMP_LOCKED = AUTH_MSG.tempLocked;
const MSG_ACCOUNT_LOCKED = AUTH_MSG.accountLocked;
const MSG_WRONG_CODE = AUTH_MSG.wrongCode;
const OTP_LENGTH = 6;

const credentialsSchema = z.object({
  // BR-02: mọi định dạng email hợp lệ (QĐ-43), tối đa 100 ký tự (QĐ-73)
  email: z
    .string()
    .trim()
    .min(1, authMsg("emailRequired")) // MSG-A01-08
    .max(100)
    .pipe(z.email(authMsg("emailInvalid"))), // MSG-A01-10,
  // BR-02, QĐ-70: ô mật khẩu nhận tối đa 20 ký tự (chặn ở ô nhập)
  password: z.string().min(1, authMsg("passwordRequired")), // MSG-A01-09
});
type Credentials = z.infer<typeof credentialsSchema>;

/** Khung cảnh báo trên form (MSG-A01-02, MSG-A01-03) hoặc lỗi chung khác. */
type Alert = { code: string; params?: Record<string, string | number> } | { text: string };

/**
 * ADM-01 Đăng nhập: bước Email + Mật khẩu (AC-01), rồi mã xác thực 2 bước với vai trò bắt buộc
 * (BR-04) hoặc cài 2 bước lần đầu (A2). Lỗi mạng / máy chủ hiện banner đầu trang, giữ nội dung đã
 * nhập (E4).
 */
export function LoginForm({ next, children }: { next?: string; children?: React.ReactNode }) {
  const router = useRouter();
  const [step, setStep] = useState<"credentials" | "totp" | "totp-setup">("credentials");
  const [setup, setSetup] = useState<{ secret: string; uri: string } | null>(null);
  const [code, setCode] = useState("");
  const [codeError, setCodeError] = useState<string>();
  const [alert, setAlert] = useState<Alert | null>(null);
  const [connection, setConnection] = useState<"network" | "serverBusy" | null>(null);
  const retryRef = useRef<() => void>(() => undefined);

  const form = useForm<Credentials>({
    resolver: zodResolver(credentialsSchema),
    defaultValues: { email: "", password: "" },
  });

  /** BR-06: về trang đang mở trước khi hết phiên (BR-05), không có thì màn mặc định theo vai trò. */
  const goHome = (role: LoginStep["role"]) => {
    const target = safeNextPath(next) ?? (role ? DEFAULT_SCREEN_HREF[role] : "/");
    router.replace(target);
    router.refresh();
  };

  const onStep = (result: LoginStep) => {
    setConnection(null);
    setAlert(null);
    if (result.step === "AUTHENTICATED") return goHome(result.role);
    setCode("");
    setCodeError(undefined);
    if (result.step === "TOTP_SETUP_REQUIRED" && result.totpSecret && result.totpUri) {
      setSetup({ secret: result.totpSecret, uri: result.totpUri });
      setStep("totp-setup");
    } else {
      setStep("totp");
    }
  };

  /** Lỗi chung: mất mạng / máy chủ (E4), khung cảnh báo (E2, E3). Trả `true` nếu đã xử lý. */
  const handleCommonError = (error: unknown, retry: () => void): boolean => {
    retryRef.current = retry;
    if (error instanceof NetworkError) {
      setConnection("network"); // MSG-A01-05
      return true;
    }
    if (!(error instanceof ApiError) || error.status >= 500) {
      setConnection("serverBusy"); // MSG-A01-06
      return true;
    }
    setConnection(null);
    if (error.code === MSG_TEMP_LOCKED || error.code === MSG_ACCOUNT_LOCKED) {
      setAlert({ code: error.code, params: error.params });
      return true;
    }
    return false;
  };

  const passwordLogin = useMutation({
    mutationFn: (v: Credentials) => loginWithPassword(v.email.trim(), v.password),
    meta: { silentError: true },
    onSuccess: onStep,
    onError: (error, values) => {
      if (handleCommonError(error, () => passwordLogin.mutate(values))) return;
      if (error instanceof ApiError && error.code === MSG_WRONG_CREDENTIALS) {
        // E1: dòng lỗi dưới ô mật khẩu, không nói rõ sai ô nào
        setAlert(null);
        form.setError("password", { message: requireMsg(MSG_WRONG_CREDENTIALS).body });
        return;
      }
      setAlert({ text: error instanceof ApiError ? (error.displayMessage ?? "") : "" });
    },
  });

  const totp = useMutation({
    mutationFn: (value: string) => verifyTotp(value),
    meta: { silentError: true },
    onSuccess: onStep,
    onError: (error, value) => {
      if (handleCommonError(error, () => totp.mutate(value))) {
        if (error instanceof ApiError && error.status < 500) backToCredentials();
        return;
      }
      if (error instanceof ApiError && error.code === MSG_WRONG_CODE) {
        setCode("");
        setCodeError(requireMsg(MSG_WRONG_CODE).body); // V-04
        return;
      }
      // Vé 2 bước hết hạn (5 phút): quay lại bước mật khẩu, hiện lý do
      backToCredentials();
      setAlert({ text: error instanceof ApiError ? (error.displayMessage ?? "") : "" });
    },
  });

  const backToCredentials = () => {
    setStep("credentials");
    setSetup(null);
    setCode("");
    setCodeError(undefined);
    form.setValue("password", "");
  };

  const submitCode = (value: string) => {
    if (value.length !== OTP_LENGTH) {
      setCodeError("Bạn nhập đủ 6 số.");
      return;
    }
    setCodeError(undefined);
    totp.mutate(value);
  };

  const errors = form.formState.errors;
  const pending = passwordLogin.isPending || totp.isPending;

  return (
    <>
      {connection && (
        <NetworkBanner
          kind={connection}
          onRetry={() => {
            setConnection(null);
            retryRef.current();
          }}
        />
      )}
      <div className={styles.page}>
        <div className={styles.card}>
          <Logo size={40} suffix="Admin" />

          {step === "credentials" ? (
            <form
              className={styles.form}
              noValidate
              onSubmit={form.handleSubmit((v) => passwordLogin.mutate(v))}
            >
              <div className={styles.heading}>
                <h1 className={styles.title}>Đăng nhập</h1>
                <p className={styles.muted}>Đăng nhập bằng tài khoản quản trị được cấp.</p>
              </div>
              <LoginAlert alert={alert} />
              <Input
                label="Email"
                type="email"
                autoComplete="username"
                maxLength={100}
                autoFocus
                required
                error={errors.email?.message}
                {...form.register("email")}
              />
              <Input
                label="Mật khẩu"
                type="password"
                autoComplete="current-password"
                maxLength={PASSWORD_MAX_LENGTH}
                required
                error={errors.password?.message}
                {...form.register("password")}
              />
              <Button type="submit" block loading={passwordLogin.isPending} disabled={pending}>
                Đăng nhập
              </Button>
              <Link href="/forgot-password" className={styles.link}>
                Quên mật khẩu?
              </Link>
            </form>
          ) : (
            <form
              className={styles.form}
              noValidate
              onSubmit={(e) => {
                e.preventDefault();
                submitCode(code);
              }}
            >
              <div className={styles.heading}>
                <h1 className={styles.title}>
                  {step === "totp-setup" ? "Cài xác thực 2 bước" : "Nhập mã xác thực"}
                </h1>
                <p className={styles.muted}>
                  {step === "totp-setup"
                    ? "Tài khoản của bạn bắt buộc xác thực 2 bước. Cài một lần trước khi vào trang."
                    : "Mở ứng dụng xác thực trên điện thoại và nhập mã 6 số."}
                </p>
              </div>
              {step === "totp-setup" && setup && (
                <TotpSetupGuide secret={setup.secret} uri={setup.uri} />
              )}
              <OtpInput
                label={step === "totp-setup" ? "Mã 6 số trong ứng dụng" : "Mã xác thực"}
                value={code}
                onChange={(v) => {
                  setCode(v);
                  if (codeError) setCodeError(undefined);
                }}
                onComplete={submitCode}
                length={OTP_LENGTH}
                error={codeError}
                disabled={totp.isPending}
                autoFocus={step === "totp"}
              />
              <Button type="submit" block loading={totp.isPending} disabled={pending}>
                Xác nhận
              </Button>
              <button type="button" className={styles.link} onClick={backToCredentials}>
                Quay lại đăng nhập
              </button>
            </form>
          )}
          {children}
        </div>
      </div>
    </>
  );
}

/** MSG-A01-02 (khung cảnh báo + nút "Quên mật khẩu?"), MSG-A01-03, lỗi chung khác. */
function LoginAlert({ alert }: { alert: Alert | null }) {
  if (!alert) return null;
  if ("text" in alert) return alert.text ? <Banner tone="danger">{alert.text}</Banner> : null;
  const msg = requireMsg(alert.code);
  const body = fillMsgParams(msg.body, alert.params ?? {});
  if (alert.code === MSG_TEMP_LOCKED) {
    return (
      <Banner
        tone="warning"
        title={msg.title}
        action={
          <Link href="/forgot-password" className={styles.alertLink}>
            {msg.buttons}
          </Link>
        }
      >
        {body}
      </Banner>
    );
  }
  return (
    <Banner tone="danger" title={msg.title}>
      {body}
    </Banner>
  );
}
