import {
  StampIconOptions,
  StampPicture,
  StampPreview,
  type StampDifficulty,
} from "@/components/stamps";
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
  const selected = [...icons, ...(current ? [current] : [])].find((i) => i.id === value) ?? null;
  return (
    <div className={styles.stampPicker}>
      <StampIconOptions
        icons={icons}
        current={current}
        value={value}
        onChange={onChange}
        label="Hình tem"
        fallback={{
          label: "Theo độ khó",
          picture: <StampPicture icon={null} difficulty={difficulty} size={36} />,
        }}
        difficulty={difficulty}
        disabled={disabled}
      />
      <StampPreview icon={selected} difficulty={difficulty} city={city} size={120} />
    </div>
  );
}
