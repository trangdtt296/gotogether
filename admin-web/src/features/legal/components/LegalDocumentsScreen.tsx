"use client";

import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Tabs } from "radix-ui";
import { useState } from "react";
import { DataTable, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button, Card } from "@/components/ui";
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
import { PublishVersionForm } from "./PublishVersionForm";
import { VersionDetail } from "./VersionDetail";
import styles from "./legal.module.css";

const COLUMNS: Column<LegalDocumentVersion>[] = [
  { key: "version", header: "Phiên bản", mono: true, cell: (v) => v.versionLabel, width: 96 },
  { key: "effectiveAt", header: "Hiệu lực", cell: (v) => formatVnDateTime(v.effectiveAt) },
  {
    key: "reconsent",
    header: "Bắt đồng ý lại",
    cell: (v) => (v.requireReconsent ? "Có" : "Không"),
  },
  {
    key: "status",
    header: "Trạng thái",
    cell: (v) => (
      <Badge tone={VERSION_STATUS[v.status].tone}>{VERSION_STATUS[v.status].label}</Badge>
    ),
  },
  {
    key: "consent",
    header: "Đã đồng ý",
    numeric: true,
    cell: (v) => formatNumber(v.consentCount),
  },
];

const legalQueryKey = (type: LegalDocumentType) => ["admin", "legal-documents", type] as const;

/**
 * ADM-26 Điều khoản và chính sách: chọn văn bản (tab), danh sách phiên bản, xem chi tiết / xem
 * trước, tạo và đăng phiên bản mới (AC-01, AC-02).
 */
export function LegalDocumentsScreen() {
  const queryClient = useQueryClient();
  const [type, setType] = useState<LegalDocumentType>("TERMS_PRIVACY");
  const [creating, setCreating] = useState(false);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const document = LEGAL_DOCUMENTS.find((d) => d.type === type)!;

  const query = useQuery({
    queryKey: legalQueryKey(type),
    queryFn: () => unwrap(api.GET("/admin/legal-documents/{type}", { params: { path: { type } } })),
  });
  const overview = query.data;
  const versions = overview?.versions;
  // Mặc định chọn bản đang hiệu lực, chưa có thì bản mới nhất
  const selected =
    versions?.find((v) => v.id === selectedId) ??
    versions?.find((v) => v.status === "ACTIVE") ??
    versions?.[0];

  const changeType = (next: string) => {
    setType(next as LegalDocumentType);
    setCreating(false);
    setSelectedId(null);
  };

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
          !creating && (
            <Button icon="plus" onClick={() => setCreating(true)} disabled={!overview}>
              Tạo phiên bản mới
            </Button>
          )
        }
      />
      <Tabs.Root value={type} onValueChange={changeType}>
        <Tabs.List className={styles.tabs} aria-label="Chọn văn bản">
          {LEGAL_DOCUMENTS.map((d) => (
            <Tabs.Trigger key={d.type} value={d.type} className={styles.tab}>
              {d.label}
            </Tabs.Trigger>
          ))}
        </Tabs.List>
        <Tabs.Content value={type} className={styles.layout}>
          <DataTable
            label={`Phiên bản – ${document.label}`}
            columns={COLUMNS}
            rows={versions}
            getRowId={(v) => String(v.id)}
            loading={query.isPending}
            error={loadError ? { message: loadError, onRetry: () => query.refetch() } : undefined}
            empty={{
              title: "Chưa có phiên bản nào",
              description: "Đăng phiên bản đầu tiên để app hiện văn bản này khi đăng ký.",
              action: overview && !creating && (
                <Button icon="plus" onClick={() => setCreating(true)}>
                  Tạo phiên bản mới
                </Button>
              ),
            }}
            onRowClick={(v) => {
              setSelectedId(v.id);
              setCreating(false);
            }}
          />
          <div className={styles.panel}>
            {creating && overview ? (
              <PublishVersionForm
                key={type}
                type={type}
                documentLabel={document.label}
                overview={overview}
                onCancel={() => setCreating(false)}
                onPublished={(v) => {
                  setCreating(false);
                  setSelectedId(v.id);
                  void queryClient.invalidateQueries({ queryKey: legalQueryKey(type) });
                }}
              />
            ) : selected ? (
              <VersionDetail
                key={selected.id}
                version={selected}
                documentLabel={document.label}
                cancellable={selected.status === "SCHEDULED" && selected.id === versions?.[0]?.id}
                onCancelled={() => {
                  setSelectedId(null);
                  void queryClient.invalidateQueries({ queryKey: legalQueryKey(type) });
                }}
              />
            ) : (
              !query.isPending &&
              !loadError && (
                <Card>
                  <p className={styles.muted}>Chọn một phiên bản để xem nội dung.</p>
                </Card>
              )
            )}
          </div>
        </Tabs.Content>
      </Tabs.Root>
    </>
  );
}
