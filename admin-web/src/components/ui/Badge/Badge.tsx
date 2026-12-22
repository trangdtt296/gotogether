import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import styles from "./Badge.module.css";

export type Tone = "success" | "warning" | "danger" | "info" | "premium" | "neutral" | "ink";

export interface BadgeProps {
  tone?: Tone;
  /** Thay chấm tròn bằng icon. Badge luôn có chữ – không bao giờ chỉ dùng màu. */
  icon?: IconName;
  /** Nền đặc: chỉ khi badge nằm trên ảnh. */
  solid?: boolean;
  children: React.ReactNode;
}

/** Nhãn trạng thái (design system · Badge): cao 24, bo tròn, nền *-tint, chấm + chữ *-text. */
export function Badge({ tone = "neutral", icon, solid, children }: BadgeProps) {
  return (
    <span className={[styles.badge, styles[tone], solid ? styles.solid : ""].join(" ")}>
      {icon ? <Icon name={icon} size={16} /> : <span className={styles.dot} aria-hidden />}
      {children}
    </span>
  );
}

export type Difficulty = "easy" | "medium" | "hard";

const DIFFICULTY: Record<Difficulty, string> = { easy: "Dễ", medium: "Vừa", hard: "Khó" };

/** Độ khó: chữ "Dễ / Vừa / Khó" (+ điểm) trên nền màu. Cách duy nhất được phép thể hiện độ khó. */
export function DifficultyBadge({
  difficulty,
  points,
}: {
  difficulty: Difficulty;
  points?: string;
}) {
  const label = DIFFICULTY[difficulty];
  return (
    <span className={[styles.badge, styles[difficulty]].join(" ")}>
      {points ? `${label} · ${points}` : label}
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
