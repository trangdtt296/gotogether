// ADM-24 Yêu cầu xóa tài khoản và dữ liệu (trang công khai) – docs/srs/ADM-24.md
// Khung tạm của source base. Nội dung thật làm ở task ADM-24 (KAN-89).
import styles from "./delete-account.module.css";

export default function DeleteAccountPage() {
  return (
    <main className={styles.page} data-brand="app">
      <h1 className={styles.title}>Yêu cầu xóa tài khoản và dữ liệu</h1>
      <p className={styles.muted}>Trang đang phát triển.</p>
    </main>
  );
}
