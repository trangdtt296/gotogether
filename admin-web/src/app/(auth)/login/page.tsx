// ADM-01 Đăng nhập Web admin – docs/srs/ADM-01.md
// Khung source base: giao diện + trạng thái backend. Đăng nhập thật làm ở task ADM-01 (KAN-32).
import { Button, Input } from "@/components/ui";
import { isDev } from "@/lib/env";
import { BackendStatus } from "@/features/system-status/components/BackendStatus";
import styles from "./login.module.css";

export default function LoginPage() {
  return (
    <div className={styles.page}>
      <div className={styles.card}>
        <div className={styles.brand}>
          <b>G</b>GoTogether Admin
        </div>
        <p className={styles.muted}>Đăng nhập bằng tài khoản quản trị được cấp.</p>
        <Input label="Email" name="email" type="email" autoComplete="username" />
        <Input label="Mật khẩu" name="password" type="password" autoComplete="current-password" />
        <Button block disabled>
          Đăng nhập
        </Button>
        {isDev && <BackendStatus />}
      </div>
    </div>
  );
}
