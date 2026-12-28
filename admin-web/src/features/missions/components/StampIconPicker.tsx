import { StampPicture, StampPreview, type StampDifficulty } from "@/components/stamps";
import type { MissionEditorOptions } from "@/features/missions/types";
import styles from "./missions.module.css";

type Option = MissionEditorOptions["stampIcons"][number];

/** STT 11, BR-09: chọn hình tem, xem trước con dấu theo độ khó đang chọn. */
export function StampIconPicker({
  icons,
  current,
  value,
  onChange,
  difficulty,
  city,
  disabled,
}: {
  icons: Option[];
  /** Hình nhiệm vụ đang giữ; đã tắt thì vẫn hiện để giữ lại được. */
  current?: Option | null;
  value: number | null;
  onChange: (id: number | null) => void;
  difficulty: StampDifficulty;
  city?: string;
  disabled?: boolean;
}) {
  const all = current && !icons.some((i) => i.id === current.id) ? [current, ...icons] : icons;
  const selected = all.find((i) => i.id === value) ?? null;
  const item = (id: number | null, label: string, icon: Option | null) => (
    <label key={id ?? "default"} className={styles.stampOption}>
      <input
        type="radio"
        name="stampIconId"
        checked={value === id}
        disabled={disabled}
        onChange={() => onChange(id)}
      />
      <StampPicture icon={icon} difficulty={difficulty} size={36} />
      <span>{label}</span>
    </label>
  );
  return (
    <div className={styles.stampPicker}>
      <div className={styles.stampOptions} role="radiogroup" aria-label="Hình tem">
        {item(null, "Theo độ khó", null)}
        {all.map((i) => item(i.id, i.enabled ? i.name : `${i.name} (đã tắt)`, i))}
      </div>
      <StampPreview icon={selected} difficulty={difficulty} city={city} size={120} />
    </div>
  );
}
