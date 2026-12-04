"use client";

import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Tabs } from "radix-ui";
import { useState } from "react";
import { DataTable, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { formatNumber } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { formatVnDateTime } from "@/features/legal/effective-time";
import {
  LEGAL_DOCUMENTS,
  VERSION_STATUS,
  type LegalDocumentType,
  type LegalDocumentVersion,
} from "@/features/legal/types";
import { CancelScheduleButton } from "./CancelScheduleButton";
import { PublishVersionForm } from "./PublishVersionForm";
import { VersionDetail } from "./VersionDetail";
import styles from "./legal.module.css";

const legalQueryKey = (type: LegalDocumentType) => ["admin", "legal-documents", type] as const;

/**
 * ADM-26 Điều khoản và chính sách: chọn văn bản (tab), bảng phiên bản (bấm dòng xem nội dung, hủy
 * lịch bản mới nhất chưa hiệu lực), tạo và đăng phiên bản mới trong hộp thoại (AC-01, AC-02).
 */
export function LegalDocumentsScreen() {
  const queryClient = useQueryClient();
  const [type, setType] = useState<LegalDocumentType>("TERMS_PRIVACY");
  const [creating, setCreating] = useState(false);
  const [viewing, setViewing] = useState<LegalDocumentVersion | null>(null);
  const document = LEGAL_DOCUMENTS.find((d) => d.type === type)!;

  const query = useQuery({
    queryKey: legalQueryKey(type),
    queryFn: () => unwrap(api.GET("/admin/legal-documents/{type}", { params: { path: { type } } })),
  });
  const overview = query.data;
  const versions = overview?.versions;
  const refresh = () => void queryClient.invalidateQueries({ queryKey: legalQueryKey(type) });

  const columns: Column<LegalDocumentVersion>[] = [
    { key: "version", header: "Phiên bản", mono: true, cell: (v) => v.versionLabel, width: 96 },
    {
      key: "effectiveAt",
      header: "Hiệu lực",
      cell: (v) => formatVnDateTime(v.effectiveAt),
      width: 160,
    },
    {
      key: "summary",
      header: "Tóm tắt thay đổi",
      cell: (v) => (
        <span className={styles.summaryCell} title={v.changeSummary ?? undefined}>
          {v.changeSummary ?? "—"}
        </span>
      ),
    },
    {
      key: "reconsent",
      header: "Bắt đồng ý lại",
      cell: (v) => (v.requireReconsent ? "Có" : "Không"),
      width: 130,
    },
    {
      key: "status",
      header: "Trạng thái",
      cell: (v) => (
        <Badge tone={VERSION_STATUS[v.status].tone}>{VERSION_STATUS[v.status].label}</Badge>
      ),
      width: 160,
    },
    {
      key: "consent",
      header: "Đã đồng ý",
      numeric: true,
      cell: (v) => formatNumber(v.consentCount),
      width: 110,
    },
    {
      key: "actions",
      header: "",
      width: 110,
      // Chỉ bản mới nhất còn "Đã lên lịch" hủy được (máy chủ kiểm tra lại, MSG-A26-07)
      cell: (v) =>
        v.status === "SCHEDULED" && v.id === versions?.[0]?.id ? (
          <CancelScheduleButton version={v} onDone={refresh} />
        ) : null,
    },
  ];

  const loadError =
    query.error &&
    (query.error instanceof ApiError && query.error.displayMessage
      ? query.error.displayMessage
      : requireMsg(COMMON_MSG.serverBusy).body);

  return (
    <>
      <PageHeader
        title="Điều khoản và chính sách"
        description="Mỗi văn bản luôn có đúng 1 phiên bản đang hiệu lực. Phiên bản đã đăng không sửa được, chỉ tạo phiên bản mới."
        actions={
          <Button icon="plus" onClick={() => setCreating(true)} disabled={!overview}>
            Tạo phiên bản mới
          </Button>
        }
      />
      <Tabs.Root
        value={type}
        onValueChange={(next) => {
          setType(next as LegalDocumentType);
          setViewing(null);
        }}
      >
        <Tabs.List className={styles.tabs} aria-label="Chọn văn bản">
          {LEGAL_DOCUMENTS.map((d) => (
            <Tabs.Trigger key={d.type} value={d.type} className={styles.tab}>
              {d.label}
            </Tabs.Trigger>
          ))}
        </Tabs.List>
        <Tabs.Content value={type}>
          <DataTable
            label={`Phiên bản – ${document.label}`}
            columns={columns}
            rows={versions}
            getRowId={(v) => String(v.id)}
            loading={query.isPending}
            error={loadError ? { message: loadError, onRetry: () => query.refetch() } : undefined}
            empty={{
              title: "Chưa có phiên bản nào",
              description: "Đăng phiên bản đầu tiên để app hiện văn bản này khi đăng ký.",
              action: overview && (
                <Button icon="plus" onClick={() => setCreating(true)}>
                  Tạo phiên bản mới
                </Button>
              ),
            }}
            onRowClick={setViewing}
          />
        </Tabs.Content>
      </Tabs.Root>

      {viewing && (
        <VersionDetail
          version={viewing}
          documentLabel={document.label}
          onClose={() => setViewing(null)}
        />
      )}
      {creating && overview && (
        <PublishVersionForm
          key={type}
          type={type}
          documentLabel={document.label}
          overview={overview}
          onCancel={() => setCreating(false)}
          onPublished={() => {
            setCreating(false);
            refresh();
          }}
        />
      )}
    </>
  );
}
