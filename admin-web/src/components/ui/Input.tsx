import type { InputHTMLAttributes } from "react";
import styles from "./Input.module.css";

export interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label: string;
  hint?: string;
  error?: string;
}

/** Ô nhập có nhãn, gợi ý và lỗi (mockup: .fd / .inp / .inp.err). */
export function Input({ label, hint, error, id, ...rest }: InputProps) {
  const inputId = id ?? rest.name;
  return (
    <div className={styles.field}>
      <label htmlFor={inputId}>{label}</label>
      <input
        id={inputId}
        className={error ? `${styles.input} ${styles.err}` : styles.input}
        aria-invalid={Boolean(error)}
        {...rest}
      />
      {hint && !error && <span className={styles.hint}>{hint}</span>}
      {error && <span className={styles.error}>{error}</span>}
    </div>
  );
}
