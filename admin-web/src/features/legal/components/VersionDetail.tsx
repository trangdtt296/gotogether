"use client";

import { useState } from "react";
import { Badge, Button, Card } from "@/components/ui";
import { formatNumber } from "@/lib/format";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { VERSION_STATUS, type LegalDocumentVersion } from "@/features/legal/types";
import { LegalPreviewDialog } from "./LegalPreviewDialog";
import styles from "./legal.module.css";

/** Chi tiết phiên bản đang chọn trong bảng: chỉ đọc (BR-01: đã đăng không sửa được). */
export function VersionDetail({
  version,
  documentLabel,
}: {
  version: LegalDocumentVersion;
  documentLabel: string;
}) {
  const [previewing, setPreviewing] = useState(false);
  const status = VERSION_STATUS[version.status];
  return (
    <Card
      title={`Phiên bản ${version.versionLabel}`}
      actions={
        <>
          <Badge tone={status.tone}>{status.label}</Badge>
          <Button variant="secondary" size="sm" icon="eye" onClick={() => setPreviewing(true)}>
            Xem trước
          </Button>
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
