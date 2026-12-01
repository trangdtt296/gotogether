import styles from "./StatusPill.module.css";

export type PillTone = "green" | "red" | "yellow" | "blue" | "gray";

/** Nhãn trạng thái (mockup: .pl.gr / .rd / .yl / .bl / .gy). */
export function StatusPill({
  tone = "gray",
  children,
}: {
  tone?: PillTone;
  children: React.ReactNode;
}) {
  return <span className={`${styles.pill} ${styles[tone]}`}>{children}</span>;
}
