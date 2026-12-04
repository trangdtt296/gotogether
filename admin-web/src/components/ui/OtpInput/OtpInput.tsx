"use client";

import { useId } from "react";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./OtpInput.module.css";

export interface OtpInputProps {
  label: string;
  value: string;
  onChange: (value: string) => void;
  /** Đủ số ký tự (vd tự gửi khi nhập đủ 6 số). */
  onComplete?: (value: string) => void;
  length?: number;
  error?: string;
  disabled?: boolean;
  autoFocus?: boolean;
}

/**
 * Ô nhập mã số (mã xác thực 2 bước 6 số – ADM-01). Một ô `<input>` thật phủ lên các ô hiển thị:
 * dán cả mã, tự điền mã từ trình quản lý mật khẩu (`one-time-code`), trình đọc màn hình đều dùng
 * được như ô nhập thường.
 */
export function OtpInput({
  label,
  value,
  onChange,
  onComplete,
  length = 6,
  error,
  disabled,
  autoFocus,
}: OtpInputProps) {
  const id = useId();
  const errorId = `${id}-error`;
  const handle = (raw: string) => {
    const digits = raw.replace(/\D/g, "").slice(0, length);
    onChange(digits);
    if (digits.length === length) onComplete?.(digits);
  };
  return (
    <div className={styles.field}>
      <label htmlFor={id} className={styles.label}>
        {label}
      </label>
      <div className={styles.wrap}>
        <div
          className={styles.cells}
          style={{ gridTemplateColumns: `repeat(${length}, 1fr)` }}
          aria-hidden
        >
          {Array.from({ length }, (_, i) => (
            <span
              key={i}
              className={[
                styles.cell,
                value[i] ? styles.filled : "",
                i === Math.min(value.length, length - 1) ? styles.active : "",
                error ? styles.invalid : "",
              ].join(" ")}
            >
              {value[i] ?? ""}
            </span>
          ))}
        </div>
        <input
          id={id}
          className={styles.input}
          value={value}
          onChange={(e) => handle(e.target.value)}
          inputMode="numeric"
          autoComplete="one-time-code"
          pattern="[0-9]*"
          maxLength={length}
          disabled={disabled}
          autoFocus={autoFocus}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? errorId : undefined}
        />
      </div>
      {error && (
        <span id={errorId} className={styles.error} role="alert">
          <Icon name="warning" size={16} />
          {error}
        </span>
      )}
    </div>
  );
}
