"use client";

import { useEffect, useId } from "react";
import { fieldStyles, Icon } from "@/components/ui";
import styles from "./assets.module.css";

/** Ô chọn tệp PNG có nhãn, gợi ý và lỗi. */
export function FilePicker({
  label,
  hint,
  fileName,
  error,
  onPick,
}: {
  label: string;
  hint: string;
  fileName?: string;
  error?: string;
  onPick: (file: File) => void;
}) {
  const id = useId();
  return (
    <div className={styles.file}>
      <span className={fieldStyles.label}>{label}</span>
      <label htmlFor={id} className={styles.pick}>
        <Icon name={fileName ? "image" : "plus"} size={20} />
        <span className={styles.fileName}>{fileName ?? "Chọn ảnh"}</span>
        <input
          id={id}
          type="file"
          accept="image/png"
          aria-label={label}
          aria-describedby={`${id}-note`}
          aria-invalid={!!error || undefined}
          onChange={(e) => {
            const file = e.target.files?.[0];
            if (file) onPick(file);
            e.target.value = "";
          }}
        />
      </label>
      <span
        id={`${id}-note`}
        className={error ? fieldStyles.error : fieldStyles.hint}
        role={error ? "alert" : undefined}
      >
        {error ?? hint}
      </span>
    </div>
  );
}

/** Giải phóng địa chỉ tạm khi chọn ảnh khác hoặc đóng hộp thoại. */
export function RevokeUrl({ url }: { url?: string }) {
  useEffect(() => () => (url ? URL.revokeObjectURL(url) : undefined), [url]);
  return null;
}
