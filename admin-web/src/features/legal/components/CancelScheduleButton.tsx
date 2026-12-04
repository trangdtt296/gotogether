"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Button, ConfirmDialog, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { ApiError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { LEGAL_MSG, legalMsg, legalTitle } from "@/features/legal/messages";
import type { LegalDocumentVersion } from "@/features/legal/types";

const CANCEL_MSG = requireMsg(LEGAL_MSG.confirmCancel);

/**
 * Hủy lịch phiên bản mới nhất chưa tới giờ hiệu lực (MSG-A26-06 → MSG-A26-08). Máy chủ kiểm tra lại
 * điều kiện, không thỏa thì MSG-A26-07.
 */
export function CancelScheduleButton({
  version,
  onDone,
}: {
  version: LegalDocumentVersion;
  /** Gọi sau khi hủy xong hoặc máy chủ từ chối (để tải lại danh sách). */
  onDone: () => void;
}) {
  const [confirming, setConfirming] = useState(false);
  const params = { x: version.versionLabel, "thời điểm": formatVnDateTime(version.effectiveAt) };
  const [keepLabel, cancelLabel] = CANCEL_MSG.buttons.split(",").map((b) => b.trim());

  const cancel = useMutation({
    mutationFn: () =>
      unwrap(
        api.DELETE("/admin/legal-documents/{type}/versions/{versionId}", {
          params: { path: { type: version.type, versionId: version.id } },
        }),
      ),
    onSuccess: () => {
      setConfirming(false);
      toast({ tone: "success", title: legalMsg("cancelled", params) }); // MSG-A26-08
      onDone();
    },
    onError: (error) => {
      setConfirming(false);
      // MSG-A26-07 (409) và lỗi nghiệp vụ khác; mất mạng / 5xx / 403 đã báo chung
      if (error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status)) {
        toast({ tone: "danger", title: error.displayMessage ?? legalMsg("cannotCancel") });
        onDone();
      }
    },
  });

  return (
    // Nút nằm trong dòng bảng bấm được: chặn sự kiện (kể cả từ hộp thoại, React chuyển qua portal)
    // để không mở chi tiết của dòng
    <span onClick={(e) => e.stopPropagation()} onKeyDown={(e) => e.stopPropagation()}>
      <Button variant="destructive" size="sm" onClick={() => setConfirming(true)}>
        Hủy lịch
      </Button>
      {confirming && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !cancel.isPending && setConfirming(false)}
          title={legalTitle(CANCEL_MSG.title, params)}
          description={legalMsg("confirmCancel", params)}
          cancelLabel={keepLabel ?? "Không"}
          confirmLabel={cancelLabel ?? "Hủy lịch"}
          loading={cancel.isPending}
          onConfirm={() => cancel.mutate()}
        />
      )}
    </span>
  );
}
