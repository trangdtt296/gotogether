"use client";

import { Button, Dialog } from "@/components/ui";
import { ROLE_LABEL } from "@/lib/auth/permissions";
import { useSession } from "@/lib/auth/session-context";
import styles from "./AccountMenu.module.css";

/** Hồ sơ của tài khoản quản trị đang đăng nhập (ADM-01 A4), chỉ xem. */
export function ProfileDialog({ onClose }: { onClose: () => void }) {
  const { email, role, displayName } = useSession();
  return (
    <Dialog
      open
      size="sm"
      onOpenChange={(o) => !o && onClose()}
      title="Hồ sơ"
      actions={
        <Button variant="secondary" onClick={onClose}>
          Đóng
        </Button>
      }
    >
      <dl className={styles.profile}>
        <dt>Họ tên</dt>
        <dd>{displayName ?? "Chưa đặt"}</dd>
        <dt>Email</dt>
        <dd>{email}</dd>
        <dt>Vai trò</dt>
        <dd>{ROLE_LABEL[role]}</dd>
      </dl>
    </Dialog>
  );
}
