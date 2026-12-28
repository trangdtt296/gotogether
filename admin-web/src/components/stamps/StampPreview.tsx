import styles from "./stamps.module.css";
import { StampPicture, type StampDifficulty, type StampIconRef } from "./StampPicture";

const NAMES: Record<StampDifficulty, string> = { EASY: "Dễ", MEDIUM: "Vừa", HARD: "Khó" };
const octagon = (r: number) =>
  Array.from({ length: 8 }, (_, i) => {
    const a = Math.PI / 8 + (i * Math.PI) / 4;
    return `${(60 + r * Math.cos(a)).toFixed(1)},${(60 + r * Math.sin(a)).toFixed(1)}`;
  }).join(" ");

/** Con dấu như trên app (APP-22 STT 5): Dễ tròn, Vừa chữ nhật, Khó 8 cạnh. */
export function StampPreview({
  icon,
  difficulty,
  city = "Hà Nội",
  size = 96,
}: {
  icon: StampIconRef | null;
  difficulty: StampDifficulty;
  city?: string;
  size?: number;
}) {
  const shape = (inset: number, strokeWidth: number) => {
    if (difficulty === "EASY")
      return <circle cx="60" cy="60" r={60 - inset} {...{ strokeWidth }} />;
    if (difficulty === "HARD")
      return <polygon points={octagon((60 - inset) * 1.06)} strokeWidth={strokeWidth} />;
    return (
      <rect
        x={inset}
        y={inset + 8.4}
        width={120 - 2 * inset}
        height={103.2 - 2 * inset}
        strokeWidth={strokeWidth}
      />
    );
  };
  const name = city.toUpperCase();
  return (
    <svg
      role="img"
      aria-label={`Xem trước tem ${NAMES[difficulty]}`}
      width={size}
      height={size}
      viewBox="0 0 120 120"
      className={styles.stamp}
      data-difficulty={difficulty}
    >
      <g fill="none" stroke="currentColor">
        {shape(4, 4)}
        {shape(10, 1.5)}
      </g>
      <g className={styles.ink}>
        {/* Tên dài co lại cho vừa lòng con dấu như app */}
        <text x="60" y="37" fontSize={Math.min(13, 86 / name.length)}>
          {name}
        </text>
        <text x="60" y="93" fontSize="11">
          28.12.2026
        </text>
      </g>
      <StampPicture icon={icon} difficulty={difficulty} size={36} x={42} y={42} />
    </svg>
  );
}
