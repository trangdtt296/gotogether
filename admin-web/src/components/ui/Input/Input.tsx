import type { InputHTMLAttributes, TextareaHTMLAttributes } from "react";
import { Dropdown, type DropdownProps } from "@/components/ui/Dropdown/Dropdown";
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

export interface SelectProps
  extends FieldMeta, Omit<DropdownProps, "required" | "aria-invalid" | "aria-describedby"> {}

/** Ô chọn có nhãn / gợi ý / lỗi (bọc `Dropdown`). */
export function Select({ label, hint, error, lockedReason, required, id, ...rest }: SelectProps) {
  return (
    <Field {...{ id, label, hint, error, lockedReason, required }}>
      {({ readOnly, ...control }) => (
        <Dropdown
          {...control}
          {...rest}
          aria-required={required}
          disabled={readOnly || rest.disabled}
        />
      )}
    </Field>
  );
}
