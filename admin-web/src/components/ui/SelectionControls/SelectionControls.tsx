"use client";

import { useId } from "react";
import {
  Checkbox as RadixCheckbox,
  RadioGroup as RadixRadio,
  Switch as RadixSwitch,
} from "radix-ui";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./SelectionControls.module.css";

interface CheckboxProps {
  checked: boolean;
  onCheckedChange: (checked: boolean) => void;
  label?: React.ReactNode;
  /** Bắt buộc khi không có `label` (vd checkbox chọn hàng trong bảng). */
  "aria-label"?: string;
  disabled?: boolean;
  id?: string;
}

/** Checkbox 18px (vùng chạm 32): viền border-strong; chọn = nền brand-ink + dấu tick. */
export function Checkbox({
  checked,
  onCheckedChange,
  label,
  disabled,
  id,
  ...aria
}: CheckboxProps) {
  const autoId = useId();
  const controlId = id ?? autoId;
  return (
    <span className={styles.row} data-disabled={disabled || undefined}>
      <RadixCheckbox.Root
        id={controlId}
        className={styles.checkbox}
        checked={checked}
        onCheckedChange={(v) => onCheckedChange(v === true)}
        disabled={disabled}
        aria-label={aria["aria-label"]}
      >
        <RadixCheckbox.Indicator className={styles.indicator}>
          <Icon name="check" size={16} />
        </RadixCheckbox.Indicator>
      </RadixCheckbox.Root>
      {label && <label htmlFor={controlId}>{label}</label>}
    </span>
  );
}

interface SwitchProps {
  checked: boolean;
  onCheckedChange: (checked: boolean) => void;
  label: React.ReactNode;
  disabled?: boolean;
}

/** Switch 36×20 cho thiết lập bật / tắt: có hiệu lực ngay, hoặc khi bấm Lưu nếu nằm trong biểu mẫu. */
export function Switch({ checked, onCheckedChange, label, disabled }: SwitchProps) {
  const id = useId();
  return (
    <span className={styles.row} data-disabled={disabled || undefined}>
      <RadixSwitch.Root
        id={id}
        className={styles.switch}
        checked={checked}
        onCheckedChange={onCheckedChange}
        disabled={disabled}
      >
        <RadixSwitch.Thumb className={styles.thumb} />
      </RadixSwitch.Root>
      <label htmlFor={id}>{label}</label>
    </span>
  );
}

interface RadioGroupProps {
  value: string;
  onValueChange: (value: string) => void;
  options: { value: string; label: React.ReactNode; disabled?: boolean }[];
  "aria-label": string;
  orientation?: "horizontal" | "vertical";
}

/** Nhóm radio (phím mũi tên chuyển lựa chọn – Radix lo hành vi). */
export function RadioGroup({
  value,
  onValueChange,
  options,
  orientation = "vertical",
  ...aria
}: RadioGroupProps) {
  const baseId = useId();
  return (
    <RadixRadio.Root
      className={orientation === "horizontal" ? styles.groupH : styles.groupV}
      value={value}
      onValueChange={onValueChange}
      orientation={orientation}
      aria-label={aria["aria-label"]}
    >
      {options.map((o) => (
        <span key={o.value} className={styles.row} data-disabled={o.disabled || undefined}>
          <RadixRadio.Item
            id={`${baseId}-${o.value}`}
            value={o.value}
            disabled={o.disabled}
            className={styles.radio}
          >
            <RadixRadio.Indicator className={styles.dot} />
          </RadixRadio.Item>
          <label htmlFor={`${baseId}-${o.value}`}>{o.label}</label>
        </span>
      ))}
    </RadixRadio.Root>
  );
}
