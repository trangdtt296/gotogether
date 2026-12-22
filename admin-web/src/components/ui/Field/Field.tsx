import { useId } from "react";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./Field.module.css";

export interface FieldMeta {
  label: string;
  /** Hướng dẫn dưới ô (ẩn khi có lỗi). */
  hint?: string;
  /** Chữ lỗi lấy từ mã MSG; hiện ngay dưới ô. */
  error?: string;
  /** Trường bị khóa theo quy tắc nghiệp vụ: hiện chỉ đọc + lý do, không ẩn (vd ADM-04). */
  lockedReason?: string;
  required?: boolean;
}

interface FieldProps extends FieldMeta {
  id?: string;
  /** Vẽ control, nhận id + aria-* đã nối sẵn. */
  children: (control: {
    id: string;
    "aria-invalid"?: boolean;
    "aria-describedby"?: string;
    readOnly?: boolean;
  }) => React.ReactNode;
}

/** Khung chung cho ô nhập admin: nhãn admin-label ở trên, gợi ý / lỗi admin-table ở dưới. */
export function Field({ id, label, hint, error, lockedReason, required, children }: FieldProps) {
  const autoId = useId();
  const controlId = id ?? autoId;
  const noteId = `${controlId}-note`;
  const note = error ?? lockedReason ?? hint;
  return (
    <div className={styles.field}>
      <label htmlFor={controlId} className={styles.label}>
        {label}
        {required && (
          <span className={styles.required} aria-hidden>
            *
          </span>
        )}
      </label>
      {children({
        id: controlId,
        "aria-invalid": error ? true : undefined,
        "aria-describedby": note ? noteId : undefined,
        readOnly: lockedReason ? true : undefined,
      })}
      {note && (
        <span
          id={noteId}
          className={error ? styles.error : styles.hint}
          role={error ? "alert" : undefined}
        >
          {error && <Icon name="warning" size={16} />}
          {!error && lockedReason && <Icon name="lock" size={16} />}
          {note}
        </span>
      )}
    </div>
  );
}

export { styles as fieldStyles };
