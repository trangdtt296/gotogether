import styles from "./Card.module.css";

/** Khung thẻ trắng (mockup: .card). */
export function Card({ title, children }: { title?: string; children: React.ReactNode }) {
  return (
    <section className={styles.card}>
      {title && <h3 className={styles.title}>{title}</h3>}
      {children}
    </section>
  );
}
