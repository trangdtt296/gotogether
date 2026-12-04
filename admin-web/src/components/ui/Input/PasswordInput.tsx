"use client";

import { useState, type InputHTMLAttributes } from "react";
import { Icon } from "@/components/ui/Icon/Icon";
import { fieldStyles } from "@/components/ui/Field/Field";
import styles from "./PasswordInput.module.css";

type ControlProps = Omit<InputHTMLAttributes<HTMLInputElement>, "children" | "type"> & {
  ref?: React.Ref<HTMLInputElement>;
};

/**
 * Ô mật khẩu: nút icon con mắt bên phải để ẩn / hiện (mặc định ẩn). Đang ẩn hiện mắt mở
 * (bấm để hiện), đang hiện hiện mắt gạch (bấm để ẩn); trình đọc màn hình đọc
 * "Hiện mật khẩu" / "Ẩn mật khẩu". Dùng qua `<Input type="password">`.
 */
export function PasswordInput({ className, disabled, readOnly, ...rest }: ControlProps) {
  const [visible, setVisible] = useState(false);
  return (
    <div className={styles.wrap}>
      <input
        {...rest}
        type={visible ? "text" : "password"}
        disabled={disabled}
        readOnly={readOnly}
        autoCapitalize="off"
        autoCorrect="off"
        spellCheck={false}
        className={[fieldStyles.control, styles.control, className ?? ""].join(" ")}
      />
      <button
        type="button"
        className={styles.toggle}
        onClick={() => setVisible((v) => !v)}
        disabled={disabled || readOnly}
        aria-label={visible ? "Ẩn mật khẩu" : "Hiện mật khẩu"}
        aria-pressed={visible}
        aria-controls={rest.id}
      >
        <Icon name={visible ? "eye-off" : "eye"} size={20} />
      </button>
    </div>
  );
}
