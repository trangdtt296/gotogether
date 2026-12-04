import type { InputHTMLAttributes, SelectHTMLAttributes, TextareaHTMLAttributes } from "react";
import { Field, type FieldMeta, fieldStyles } from "@/components/ui/Field/Field";
import { PasswordInput } from "./PasswordInput";

type Native<T> = Omit<T, "children">;

export interface InputProps extends FieldMeta, Native<InputHTMLAttributes<HTMLInputElement>> {
  /** React 19: ref là prop thường; react-hook-form `register()` cần ref để focus ô lỗi. */
  ref?: React.Ref<HTMLInputElement>;
}

/**
 * Ô nhập admin (design system · AdminControls): cao 40, bo radius-sm, nhãn ở trên.
 * `type="password"`: tự có nút icon con mắt ẩn / hiện mật khẩu (PasswordInput).
 */
export function Input({
  label,
  hint,
  error,
  lockedReason,
  required,
  id,
  className,
  ...rest
}: InputProps) {
  return (
    <Field {...{ id: id ?? rest.name, label, hint, error, lockedReason, required }}>
      {(control) =>
        rest.type === "password" ? (
          <PasswordInput
            className={className}
            required={required}
            {...control}
            {...rest}
            readOnly={control.readOnly ?? rest.readOnly}
          />
        ) : (
          <input
            className={[fieldStyles.control, className ?? ""].join(" ")}
            required={required}
            {...control}
            {...rest}
            readOnly={control.readOnly ?? rest.readOnly}
          />
        )
      }
    </Field>
  );
}

export interface TextareaProps
  extends FieldMeta, Native<TextareaHTMLAttributes<HTMLTextAreaElement>> {
  ref?: React.Ref<HTMLTextAreaElement>;
}

/** Ô nhập nhiều dòng, cao tối thiểu 96. */
export function Textarea({
  label,
  hint,
  error,
  lockedReason,
  required,
  id,
  ...rest
}: TextareaProps) {
  return (
    <Field {...{ id: id ?? rest.name, label, hint, error, lockedReason, required }}>
      {(control) => (
        <textarea
          className={fieldStyles.control}
          required={required}
          {...control}
          {...rest}
          readOnly={control.readOnly ?? rest.readOnly}
        />
      )}
    </Field>
  );
}

export interface SelectOption {
  value: string;
  label: string;
  disabled?: boolean;
}

export interface SelectProps extends FieldMeta, Native<SelectHTMLAttributes<HTMLSelectElement>> {
  options: SelectOption[];
  ref?: React.Ref<HTMLSelectElement>;
  /** Dòng đầu chưa chọn, vd "Chọn thành phố". */
  placeholder?: string;
}

/** Ô chọn (select gốc của trình duyệt – bàn phím, trình đọc màn hình sẵn có). */
export function Select({
  label,
  hint,
  error,
  lockedReason,
  required,
  id,
  options,
  placeholder,
  ...rest
}: SelectProps) {
  return (
    <Field {...{ id: id ?? rest.name, label, hint, error, lockedReason, required }}>
      {({ readOnly, ...control }) => (
        <select
          className={fieldStyles.control}
          required={required}
          {...control}
          {...rest}
          disabled={readOnly || rest.disabled}
        >
          {placeholder !== undefined && <option value="">{placeholder}</option>}
          {options.map((o) => (
            <option key={o.value} value={o.value} disabled={o.disabled}>
              {o.label}
            </option>
          ))}
        </select>
      )}
    </Field>
  );
}
