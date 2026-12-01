import { isDev } from "@/lib/env";
import styles from "./Topbar.module.css";

/** Thanh trên: nhãn môi trường, vai trò, tài khoản (dữ liệu thật làm ở KAN-15 / ADM-01). */
export function Topbar() {
  return (
    <header className={styles.topbar}>
      {isDev && <span className={styles.env}>DEV</span>}
      <div className={styles.user}>
        <span className={styles.role}>Quản trị</span>
        <span>admin@gotogether.vn</span>
        <span className={styles.avatar}>AD</span>
      </div>
    </header>
  );
}
