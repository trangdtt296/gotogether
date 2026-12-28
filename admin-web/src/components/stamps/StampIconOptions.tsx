import type { ReactNode } from "react";
import { StampPicture, type StampDifficulty, type StampIconRef } from "./StampPicture";
import styles from "./stamps.module.css";

export interface StampIconOption extends StampIconRef {
  id: number;
  name: string;
  enabled: boolean;
}

/** Lưới chọn hình từ danh sách ở ADM-20 tab Tem, dùng cho nhiệm vụ (ADM-04) và huy hiệu (ADM-20). */
export function StampIconOptions({
  icons,
  current,
  value,
  onChange,
  label,
  fallback,
  difficulty,
  disabled,
}: {
  icons: StampIconOption[];
  /** Hình đang giữ; đã tắt thì vẫn hiện để giữ lại được (ADM-20 BR-07). */
  current?: StampIconOption | null;
  value: number | null;
  onChange: (id: number | null) => void;
  label: string;
  /** Lựa chọn "không chọn hình"; bỏ trống khi bắt buộc chọn. */
  fallback?: { label: string; picture: ReactNode };
  difficulty?: StampDifficulty;
  disabled?: boolean;
}) {
  const all = current && !icons.some((i) => i.id === current.id) ? [current, ...icons] : icons;
  const item = (id: number | null, text: string, picture: ReactNode) => (
    <label key={id ?? "default"} className={styles.option}>
      <input
        type="radio"
        name="stampIconId"
        checked={value === id}
        disabled={disabled}
        onChange={() => onChange(id)}
      />
      <span className={styles.picture}>{picture}</span>
      <span>{text}</span>
    </label>
  );
  return (
    <div className={styles.options} role="radiogroup" aria-label={label}>
      {fallback && item(null, fallback.label, fallback.picture)}
      {all.map((i) =>
        item(
          i.id,
          i.enabled ? i.name : `${i.name} (đã tắt)`,
          <StampPicture icon={i} difficulty={difficulty} size={36} />,
        ),
      )}
    </div>
  );
}
