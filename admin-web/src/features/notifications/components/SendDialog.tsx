"use client";

import { Banner, Button, Dialog } from "@/components/ui";
import {
  count,
  labelOf,
  TARGETS,
  type ManualPushPreview,
  type ManualPushRequest,
} from "@/features/notifications/types";
import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";
import { PushCard } from "./PushPreview";
import styles from "./notifications.module.css";

/** MSG-A21-01: xem lại nội dung, đối tượng, số người nhận rồi mới gửi (AC-01, BR-01, BR-03). */
export function SendDialog({
  request,
  audience,
  preview,
  loading,
  onCancel,
  onConfirm,
}: {
  request: ManualPushRequest;
  /** Tên đối tượng để hiển thị, vd "Tất cả người chơi" hoặc tên thành phố. */
  audience: string;
  preview: ManualPushPreview;
  loading: boolean;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  const msg = requireMsg("MSG-A21-01");
  const [cancel = "", confirm = ""] = msgButtons(msg);
  const { recipientCount, pushCount, limitedCount } = preview;
  const nobody = recipientCount === 0;
  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !loading && onCancel()}
      title={msg.title}
      description={msg.body}
      actions={
        <>
          <Button variant="secondary" onClick={onCancel} disabled={loading}>
            {cancel}
          </Button>
          <Button onClick={onConfirm} loading={loading} disabled={nobody}>
            {fillMsgParams(confirm, { n: count(recipientCount) })}
          </Button>
        </>
      }
    >
      <div className={styles.confirm}>
        <div className={styles.confirmPush}>
          <PushCard title={request.title} body={request.body} />
        </div>
        <dl className={styles.summary}>
          <dt>Gửi tới</dt>
          <dd>{audience}</dd>
          <dt>Khi bấm mở</dt>
          <dd>{labelOf(TARGETS, request.target)}</dd>
        </dl>
        {nobody ? (
          <Banner tone="warning">
            Đối tượng này chưa có người chơi nào. Bạn chọn đối tượng khác nhé.
          </Banner>
        ) : (
          <>
            <dl className={styles.reach}>
              <div>
                <dt>Hiện trên điện thoại</dt>
                <dd>{count(pushCount)}</dd>
              </div>
              <div>
                <dt>Có trong mục Thông báo của app</dt>
                <dd>{count(recipientCount)}</dd>
              </div>
            </dl>
            {pushCount === 0 && (
              <Banner tone="warning">
                {limitedCount > 0
                  ? "Người bật thông báo đều đã nhận đủ trong 7 ngày qua. Lần này họ chỉ thấy khi mở app."
                  : "Chưa có điện thoại nào nhận được. Người chơi chỉ thấy khi mở app."}
              </Banner>
            )}
            {pushCount > 0 && limitedCount > 0 && (
              <p className={styles.note}>
                {count(limitedCount)} người đã nhận đủ thông báo trong 7 ngày qua nên chỉ thấy trong
                app.
              </p>
            )}
          </>
        )}
      </div>
    </Dialog>
  );
}
