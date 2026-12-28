"use client";

import { useState } from "react";
import { Banner, Button, Dialog } from "@/components/ui";
import { DIFFICULTY_LABEL } from "@/features/missions/types";
import type { Schema } from "@/lib/api/client";
import { formatVnDateTime } from "@/lib/effective-time";
import { API_PROXY_PATH } from "@/lib/env";
import styles from "./groups.module.css";

/** ADM-17 AC-02: ảnh kép của một lượt hoàn thành, chỉ xem. */
export function CompletionPhotoDialog({
  groupId,
  row,
  onClose,
}: {
  groupId: number;
  row: Schema<"GroupCompletionRow">;
  onClose: () => void;
}) {
  const [failed, setFailed] = useState(false);
  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      size="lg"
      title={`${row.missionCode} ${row.missionTitle}`}
      description={`${formatVnDateTime(row.completedAt)} · ${row.seasonName} · ${DIFFICULTY_LABEL[row.difficulty]} · app đếm ${row.faceCount} khuôn mặt`}
      actions={
        <Button variant="secondary" onClick={onClose}>
          Đóng
        </Button>
      }
    >
      {failed ? (
        <Banner tone="warning">Không tải được ảnh. Đóng rồi mở lại để thử.</Banner>
      ) : (
        <img
          className={styles.photo}
          src={`${API_PROXY_PATH}/admin/groups/${groupId}/completions/${row.completionId}/photo`}
          alt={`Ảnh kép của nhiệm vụ ${row.missionTitle}`}
          onError={() => setFailed(true)}
        />
      )}
    </Dialog>
  );
}
