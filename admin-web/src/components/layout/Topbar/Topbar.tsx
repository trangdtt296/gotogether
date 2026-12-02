import { Badge } from "@/components/ui";
import { isDev } from "@/lib/env";
import styles from "./Topbar.module.css";

/** Thanh trên (cao 56): nhãn môi trường, vai trò, tài khoản (dữ liệu thật làm ở KAN-15 / ADM-01). */
export function Topbar() {
  return (
    <header className={styles.topbar}>
      {isDev && (
        <Badge tone="warning" solid icon="settings">
          DEV
        </Badge>
      )}
      <div className={styles.user}>
        <Badge tone="neutral" icon="profile">
          Quản trị
        </Badge>
        <span>admin@gotogether.vn</span>
        <span className={styles.avatar} aria-hidden>
          AD
        </span>
      </div>
    </header>
  );
}
