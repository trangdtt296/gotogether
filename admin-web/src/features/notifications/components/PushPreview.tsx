import { Logo } from "@/components/ui";
import styles from "./notifications.module.css";

/** Một thông báo như người chơi thấy trên điện thoại. */
export function PushCard({ title, body }: { title: string; body: string }) {
  return (
    <div className={styles.push}>
      <Logo size={36} showWordmark={false} />
      <div className={styles.pushText}>
        <strong>{title.trim() || "Tiêu đề"}</strong>
        <span>{body.trim() || "Nội dung thông báo"}</span>
      </div>
    </div>
  );
}

/** Xem trước thông báo trên màn khóa điện thoại. */
export function PushPreview({ title, body }: { title: string; body: string }) {
  return (
    <figure className={styles.preview} aria-label="Xem trước trên điện thoại">
      <figcaption className={styles.note}>Xem trước trên điện thoại</figcaption>
      <div className={styles.phone}>
        <PushCard title={title} body={body} />
      </div>
    </figure>
  );
}
