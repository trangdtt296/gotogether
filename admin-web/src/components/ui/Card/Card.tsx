import styles from "./Card.module.css";

export interface CardProps {
  title?: string;
  /** Nút / liên kết bên phải tiêu đề. */
  actions?: React.ReactNode;
  children: React.ReactNode;
  className?: string;
}

/**
 * Thẻ admin (design system · Card): nền surface-card, bo radius-md, viền border-hairline,
 * shadow-card trên nền surface-app. Tiêu đề admin-h2. Không lồng thẻ trong thẻ.
 */
export function Card({ title, actions, children, className }: CardProps) {
  return (
    <section className={[styles.card, className ?? ""].join(" ")}>
      {(title || actions) && (
        <header className={styles.header}>
          {title && <h2 className={styles.title}>{title}</h2>}
          {actions && <div className={styles.actions}>{actions}</div>}
        </header>
      )}
      {children}
    </section>
  );
}
