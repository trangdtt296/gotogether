"use client";

import { Badge, Drawer, RichText } from "@/components/ui";
import { formatNumber } from "@/lib/format";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { VERSION_STATUS, type LegalDocumentVersion } from "@/features/legal/types";
import styles from "./legal.module.css";

/** Chi tiết một phiên bản (bấm dòng trong bảng): chỉ đọc, BR-01 đã đăng không sửa được. */
export function VersionDetail({
  version,
  documentLabel,
  onClose,
}: {
  version: LegalDocumentVersion;
  documentLabel: string;
  onClose: () => void;
}) {
  const status = VERSION_STATUS[version.status];
  return (
    <Drawer
      open
      onOpenChange={(open) => !open && onClose()}
      title={`Phiên bản ${version.versionLabel}`}
      description={documentLabel}
    >
      <div className={styles.detailStatus}>
        <Badge tone={status.tone}>{status.label}</Badge>
      </div>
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
      <div className={styles.document}>
        <RichText content={version.content} format={version.contentFormat} />
      </div>
    </Drawer>
  );
}
