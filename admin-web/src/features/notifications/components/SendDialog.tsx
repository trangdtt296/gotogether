"use client";

import { Button, Dialog } from "@/components/ui";
import { count, type ManualPushPreview } from "@/features/notifications/types";
import { fillMsgParams, requireMsg } from "@/lib/messages";
import styles from "./notifications.module.css";

/** MSG-A21-01, kèm số người chỉ thấy trong hộp thông báo và số người bị bỏ qua (BR-01, BR-03). */
export function SendDialog({
  preview,
  loading,
  onCancel,
  onConfirm,
}: {
  preview: ManualPushPreview;
  loading: boolean;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  const msg = requireMsg("MSG-A21-01");
  const { recipientCount, pushCount, limitedCount } = preview;
  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !loading && onCancel()}
      title={msg.title}
      description={fillMsgParams(msg.body, { n: count(pushCount) })}
      actions={
        <>
          <Button variant="secondary" onClick={onCancel} disabled={loading}>
            Hủy
          </Button>
          <Button onClick={onConfirm} loading={loading} disabled={recipientCount === 0}>
            Gửi
          </Button>
        </>
      }
    >
      <div className={styles.facts}>
        <p>
          {recipientCount === 0
            ? "Không có ai để gửi. Chọn đối tượng khác."
            : `${count(recipientCount)} người thấy thông báo trong app, gồm cả người không nhận đẩy.`}
        </p>
        {limitedCount > 0 && (
          <p>{count(limitedCount)} người bị bỏ qua vì đã nhận đủ thông báo trong 7 ngày qua.</p>
        )}
      </div>
    </Dialog>
  );
}
