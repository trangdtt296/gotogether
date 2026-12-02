import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import styles from "./Badge.module.css";

export type Tone = "success" | "warning" | "danger" | "info" | "premium" | "neutral";

const TONE_ICON: Record<Tone, IconName> = {
  success: "check",
  warning: "warning",
  danger: "warning",
  info: "bell",
  premium: "star",
  neutral: "clock",
};

export interface BadgeProps {
  tone?: Tone;
  /** Mặc định theo tông. Badge luôn có icon – không bao giờ chỉ dùng màu. */
  icon?: IconName;
  /** Nền đặc: chỉ khi badge nằm trên ảnh. */
  solid?: boolean;
  children: React.ReactNode;
}

/** Nhãn trạng thái (design system · Badge): cao 24, bo radius-xs, nền *-tint, chữ + icon *-text. */
export function Badge({ tone = "neutral", icon, solid, children }: BadgeProps) {
  return (
    <span className={[styles.badge, styles[tone], solid ? styles.solid : ""].join(" ")}>
      <Icon name={icon ?? TONE_ICON[tone]} size={16} />
      {children}
    </span>
  );
}

export type Difficulty = "easy" | "medium" | "hard";

const DIFFICULTY: Record<Difficulty, { label: string; dots: number }> = {
  easy: { label: "Dễ", dots: 1 },
  medium: { label: "Vừa", dots: 2 },
  hard: { label: "Khó", dots: 3 },
};

/** Độ khó: 1 / 2 / 3 chấm + chữ "Dễ / Vừa / Khó" (+ điểm). Cách duy nhất được phép thể hiện độ khó. */
export function DifficultyBadge({
  difficulty,
  points,
}: {
  difficulty: Difficulty;
  points?: string;
}) {
  const d = DIFFICULTY[difficulty];
  return (
    <span className={[styles.badge, styles[difficulty]].join(" ")}>
      <span className={styles.dots} aria-hidden>
        {Array.from({ length: d.dots }, (_, i) => (
          <i key={i} />
        ))}
      </span>
      {points ? `${d.label} · ${points}` : d.label}
    </span>
  );
}

/** Số đếm việc cần làm (sidebar, tab): nền action-strong, chữ 11px, tối đa "99+". */
export function CountBadge({ count, label }: { count: number; label?: string }) {
  if (count <= 0) return null;
  return (
    <span className={styles.count} aria-label={label ? `${count} ${label}` : undefined}>
      {count > 99 ? "99+" : count}
    </span>
  );
}
