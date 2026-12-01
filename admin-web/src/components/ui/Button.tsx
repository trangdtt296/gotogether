import type { ButtonHTMLAttributes } from "react";
import styles from "./Button.module.css";

type Variant = "primary" | "secondary" | "ghost" | "danger";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  block?: boolean;
}

/** Nút chuẩn Web admin (mockup: .bt.p / .bt.s / .bt.g / .bt.d). */
export function Button({ variant = "primary", block, className, ...rest }: ButtonProps) {
  const cls = [styles.btn, styles[variant], block ? styles.block : "", className ?? ""]
    .filter(Boolean)
    .join(" ");
  return <button type="button" className={cls} {...rest} />;
}
