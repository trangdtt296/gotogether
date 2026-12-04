"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Badge, Button, Card, ConfirmDialog, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { formatNumber } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { LEGAL_MSG, legalMsg, legalTitle } from "@/features/legal/messages";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { VERSION_STATUS, type LegalDocumentVersion } from "@/features/legal/types";
import { LegalPreviewDialog } from "./LegalPreviewDialog";
import styles from "./legal.module.css";

const CANCEL_MSG = requireMsg(LEGAL_MSG.confirmCancel);

/**
 * Chi tiết phiên bản đang chọn trong bảng: chỉ đọc (BR-01: đã đăng không sửa được). Bản mới nhất
 * chưa tới giờ hiệu lực thì hủy lịch được (MSG-A26-06).
 */
export function VersionDetail({
  version,
  documentLabel,
  cancellable,
  onCancelled,
}: {
  version: LegalDocumentVersion;
  documentLabel: string;
  /** Bản mới nhất và đang "Đã lên lịch" (máy chủ kiểm tra lại, MSG-A26-07). */
  cancellable: boolean;
  onCancelled: () => void;
}) {
  const [previewing, setPreviewing] = useState(false);
  const [confirmingCancel, setConfirmingCancel] = useState(false);
  const status = VERSION_STATUS[version.status];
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
      setConfirmingCancel(false);
      toast({ tone: "success", title: legalMsg("cancelled", params) }); // MSG-A26-08
      onCancelled();
    },
    onError: (error) => {
      setConfirmingCancel(false);
      // MSG-A26-07 (409) và lỗi nghiệp vụ khác; mất mạng / 5xx / 403 đã báo chung
      if (error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status)) {
        toast({ tone: "danger", title: error.displayMessage ?? legalMsg("cannotCancel") });
        onCancelled();
      }
    },
  });
  return (
    <Card
      title={`Phiên bản ${version.versionLabel}`}
      actions={
        <>
          <Badge tone={status.tone}>{status.label}</Badge>
          <Button variant="secondary" size="sm" icon="eye" onClick={() => setPreviewing(true)}>
            Xem trước
          </Button>
          {cancellable && (
            <Button
              variant="destructive"
              size="sm"
              icon="close"
              onClick={() => setConfirmingCancel(true)}
            >
              Hủy lịch
            </Button>
          )}
        </>
      }
    >
      <dl className={styles.meta}>
        <dt>Hiệu lực từ</dt>
        <dd>{formatVnDateTime(version.effectiveAt)}</dd>
        <dt>Bắt đồng ý lại</dt>
        <dd>{version.requireReconsent ? "Có" : "Không"}</dd>
        <dt>Đã đồng ý</dt>
        <dd>{formatNumber(version.consentCount)} người dùng</dd>
        <dt>Đăng lúc</dt>
        <dd>{formatVnDateTime(version.publishedAt)}</dd>
      </dl>
      <p className={styles.sectionLabel}>Tóm tắt thay đổi</p>
      <p className={[styles.summary, version.changeSummary ? "" : styles.muted].join(" ")}>
        {version.changeSummary ?? "Không có"}
      </p>
      <p className={styles.sectionLabel}>Nội dung</p>
      <pre className={styles.document}>{version.content}</pre>
      {confirmingCancel && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !cancel.isPending && setConfirmingCancel(false)}
          title={legalTitle(CANCEL_MSG.title, params)}
          description={legalMsg("confirmCancel", params)}
          cancelLabel={keepLabel ?? "Không"}
          confirmLabel={cancelLabel ?? "Hủy lịch"}
          loading={cancel.isPending}
          onConfirm={() => cancel.mutate()}
        />
      )}
      {previewing && (
        <LegalPreviewDialog
          preview={{
            documentLabel,
            versionLabel: version.versionLabel,
            effectiveAt: version.effectiveAt,
            content: version.content,
            changeSummary: version.changeSummary ?? "",
            requireReconsent: version.requireReconsent,
          }}
          onClose={() => setPreviewing(false)}
        />
      )}
    </Card>
  );
}
