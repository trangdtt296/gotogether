"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  DataTable,
  Pagination,
  StatCard,
  StatCardGroup,
  FilterPanel,
  useClientTable,
  type Column,
  type RowAction,
} from "@/components/data";
import { PageHeader } from "@/components/layout";
import {
  Badge,
  Button,
  ConfirmDialog,
  Icon,
  TabPanel,
  Tabs,
  toast,
  type IconName,
} from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { api, unwrap } from "@/lib/api/client";
import { formatNumber } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { legalConfirm, legalMsg } from "@/features/legal/messages";
import { PUBLIC_LEGAL_DOCUMENTS } from "@/features/legal/public-documents";
import {
  LEGAL_DOCUMENTS,
  legalDocumentByType,
  legalPaths,
  legalQueryKey,
  VERSION_STATUS,
  type LegalDocumentDraft,
  type LegalDocumentOverview,
  type LegalDocumentType,
  type LegalDocumentVersion,
} from "@/features/legal/types";
import { VersionDetail } from "./VersionDetail";
import styles from "./legal.module.css";

const TAB_ICONS: Record<LegalDocumentType, IconName> = {
  TERMS_PRIVACY: "quote",
  SENSITIVE_DATA: "lock",
};

/** Một dòng của bảng: bản nháp (chưa có số phiên bản) hoặc phiên bản đã đăng. */
type LegalRow =
  | { kind: "draft"; id: string; draft: LegalDocumentDraft }
  | { kind: "version"; id: string; version: LegalDocumentVersion };

type PendingAction =
  | { kind: "cancel"; version: LegalDocumentVersion }
  | { kind: "deleteDraft"; draft: LegalDocumentDraft };

/** Lỗi nghiệp vụ (4xx trừ 401 / 403): mất mạng, 5xx, hết phiên, thiếu quyền đã báo chung. */
const isBusinessError = (error: unknown): error is ApiError =>
  error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status);

/**
 * ADM-26 Điều khoản và chính sách: chọn văn bản (tab), trạng thái hiện tại, 1 bảng gồm bản nháp và
 * phiên bản. Cột "Thao tác" theo trạng thái: Bản nháp (Sửa, Xóa) · Đã lên lịch (Xem, Hủy lịch –
 * chỉ bản mới nhất) · Đang hiệu lực (Xem, Trang công khai) · Hết hiệu lực (Xem). Soạn và đăng ở
 * trang soạn thảo riêng (AC-01, AC-02).
 */
export function LegalDocumentsScreen({ initialType }: { initialType: LegalDocumentType }) {
  const router = useRouter();
  const queryClient = useQueryClient();
  const [type, setType] = useState<LegalDocumentType>(initialType);
  const [viewing, setViewing] = useState<LegalDocumentVersion | null>(null);
  const [pending, setPending] = useState<PendingAction | null>(null);
  const document = legalDocumentByType(type);

  const query = useQuery({
    queryKey: legalQueryKey(type),
    queryFn: () => unwrap(api.GET("/admin/legal-documents/{type}", { params: { path: { type } } })),
  });
  const overview = query.data;
  const refresh = () => void queryClient.invalidateQueries({ queryKey: legalQueryKey(type) });

  const rows: LegalRow[] | undefined = overview && [
    ...overview.drafts.map((d) => ({ kind: "draft" as const, id: `draft-${d.id}`, draft: d })),
    ...overview.versions.map((v) => ({ kind: "version" as const, id: `v-${v.id}`, version: v })),
  ];
  const latestId = overview?.versions[0]?.id;

  const editDraft = (d: LegalDocumentDraft) => router.push(legalPaths.draft(document.slug, d.id));

  const cancel = useMutation({
    mutationFn: (v: LegalDocumentVersion) =>
      unwrap(
        api.DELETE("/admin/legal-documents/{type}/versions/{versionId}", {
          params: { path: { type: v.type, versionId: v.id } },
        }),
      ),
    onSuccess: (result) => {
      setPending(null);
      // MSG-A26-08: nội dung đã chuyển về bản nháp → mời sửa tiếp
      toast({
        tone: "success",
        title: legalMsg("cancelled", { x: result.versionLabel }),
        action: {
          label: "Sửa bản nháp",
          onClick: () => router.push(legalPaths.draft(document.slug, result.draftId)),
        },
      });
      refresh();
    },
    onError: (error) => {
      setPending(null);
      // MSG-A26-07 (409): bản đã tới giờ hiệu lực hoặc có bản mới hơn
      if (isBusinessError(error)) {
        toast({ tone: "danger", title: error.displayMessage ?? legalMsg("cannotCancel") });
        refresh();
      }
    },
  });

  const deleteDraft = useMutation({
    mutationFn: (d: LegalDocumentDraft) =>
      unwrap(
        api.DELETE("/admin/legal-documents/{type}/drafts/{draftId}", {
          params: { path: { type: d.type, draftId: d.id } },
        }),
      ),
    onSuccess: () => {
      setPending(null);
      toast({ tone: "success", title: legalMsg("draftDeleted") }); // MSG-A26-11
      refresh();
    },
    onError: (error) => {
      setPending(null);
      if (isBusinessError(error)) refresh(); // bản nháp đã bị xóa ở nơi khác
    },
  });

  // ADM-25 A1 (màn này chỉ vai trò Quản trị mở được)
  const rowActions = (row: LegalRow): RowAction[] =>
    row.kind === "draft"
      ? statusActions(row)
      : [
          ...statusActions(row),
          {
            key: "log",
            label: "Xem nhật ký",
            icon: "clock",
            onSelect: () => router.push(auditLogHref("LEGAL_DOCUMENT_VERSION", row.version.id)),
          },
        ];

  const statusActions = (row: LegalRow): RowAction[] => {
    if (row.kind === "draft") {
      return [
        { key: "edit", label: "Sửa", icon: "edit", onSelect: () => editDraft(row.draft) },
        {
          key: "delete",
          label: "Xóa",
          icon: "trash",
          tone: "danger",
          onSelect: () => setPending({ kind: "deleteDraft", draft: row.draft }),
        },
      ];
    }
    const v = row.version;
    const view: RowAction = {
      key: "view",
      label: "Xem",
      icon: "eye",
      onSelect: () => setViewing(v),
    };
    switch (v.status) {
      case "SCHEDULED":
        // Chỉ bản mới nhất còn "Đã lên lịch" hủy được (máy chủ kiểm tra lại, MSG-A26-07)
        return v.id === latestId
          ? [
              view,
              {
                key: "cancel",
                label: "Hủy lịch",
                icon: "close",
                tone: "danger",
                onSelect: () => setPending({ kind: "cancel", version: v }),
              },
            ]
          : [view];
      case "ACTIVE":
        return [
          view,
          {
            key: "public",
            label: "Trang công khai",
            icon: "external-link",
            onSelect: () =>
              window.open(PUBLIC_LEGAL_DOCUMENTS[v.type].path, "_blank", "noopener,noreferrer"),
          },
        ];
      default:
        return [view];
    }
  };

  const columns: Column<LegalRow>[] = [
    {
      key: "version",
      sortValue: (r) => (r.kind === "version" ? r.version.versionLabel : null),
      header: "Phiên bản",
      mono: true,
      width: 130,
      cell: (r) =>
        r.kind === "version" ? r.version.versionLabel : <span className={styles.muted}>—</span>,
    },
    {
      key: "status",
      sortValue: (r) => VERSION_STATUS[r.kind === "draft" ? "DRAFT" : r.version.status].label,
      header: "Trạng thái",
      width: 160,
      cell: (r) => {
        const s = VERSION_STATUS[r.kind === "draft" ? "DRAFT" : r.version.status];
        return <Badge tone={s.tone}>{s.label}</Badge>;
      },
    },
    {
      key: "effectiveAt",
      sortValue: (r) => (r.kind === "draft" ? r.draft.effectiveAt : r.version.effectiveAt),
      header: "Hiệu lực từ",
      width: 170,
      cell: (r) => {
        if (r.kind === "version") return formatVnDateTime(r.version.effectiveAt);
        return r.draft.effectiveAt ? (
          <span className={styles.muted} title="Dự kiến">
            {formatVnDateTime(r.draft.effectiveAt)}
          </span>
        ) : (
          <span className={styles.muted}>Chưa đặt</span>
        );
      },
    },
    {
      key: "summary",
      header: "Tóm tắt thay đổi",
      cell: (r) => {
        const summary = r.kind === "draft" ? r.draft.changeSummary : r.version.changeSummary;
        return summary ? (
          <span className={styles.summaryCell} title={summary}>
            {summary}
          </span>
        ) : (
          <span className={styles.muted}>—</span>
        );
      },
    },
    {
      key: "reconsent",
      header: "Hỏi đồng ý lại",
      width: 150,
      cell: (r) =>
        (r.kind === "draft" ? r.draft.requireReconsent : r.version.requireReconsent)
          ? "Có"
          : "Không",
    },
    {
      key: "consent",
      sortValue: (r) => (r.kind === "version" ? r.version.consentCount : null),
      header: "Đã đồng ý",
      numeric: true,
      width: 130,
      cell: (r) =>
        r.kind === "version" ? (
          formatNumber(r.version.consentCount)
        ) : (
          <span className={styles.muted}>—</span>
        ),
    },
    {
      key: "updatedAt",
      sortValue: (r) => (r.kind === "draft" ? r.draft.updatedAt : r.version.publishedAt),
      header: "Cập nhật",
      width: 170,
      cell: (r) => formatVnDateTime(r.kind === "draft" ? r.draft.updatedAt : r.version.publishedAt),
    },
  ];

  const view = useClientTable(rows, {
    columns,
    searchText: (r) => {
      const item = r.kind === "draft" ? r.draft : r.version;
      const label = r.kind === "version" ? r.version.versionLabel : "";
      return `${label} ${item.changeSummary ?? ""}`;
    },
    filters: [
      {
        key: "status",
        label: "Trạng thái",
        options: Object.entries(VERSION_STATUS).map(([value, s]) => ({ value, label: s.label })),
        match: (r, v) => (r.kind === "draft" ? "DRAFT" : r.version.status) === v,
      },
      {
        key: "reconsent",
        label: "Hỏi đồng ý lại",
        options: [
          { value: "yes", label: "Có" },
          { value: "no", label: "Không" },
        ],
        match: (r, v) =>
          Boolean((r.kind === "draft" ? r.draft : r.version).requireReconsent) === (v === "yes"),
      },
    ],
  });

  const loadError =
    query.error &&
    (query.error instanceof ApiError && query.error.displayMessage
      ? query.error.displayMessage
      : requireMsg(COMMON_MSG.serverBusy).body);

  const createButton = (
    <Button icon="plus" onClick={() => router.push(legalPaths.newDraft(document.slug))}>
      Tạo phiên bản mới
    </Button>
  );

  const confirm =
    pending?.kind === "cancel"
      ? legalConfirm("confirmCancel", {
          x: pending.version.versionLabel,
          "thời điểm": formatVnDateTime(pending.version.effectiveAt),
        })
      : pending?.kind === "deleteDraft"
        ? legalConfirm("confirmDeleteDraft")
        : null;

  return (
    <>
      <PageHeader
        title="Điều khoản và chính sách"
        description="Mỗi văn bản luôn có đúng 1 phiên bản đang hiệu lực. Phiên bản đã đăng không sửa được: soạn bản nháp rồi đăng thành phiên bản mới."
        actions={createButton}
      />
      <Tabs
        label="Chọn văn bản"
        items={LEGAL_DOCUMENTS.map((d) => ({
          id: d.type,
          label: d.label,
          icon: TAB_ICONS[d.type],
        }))}
        value={type}
        onValueChange={(next) => {
          const t = next as LegalDocumentType;
          setType(t);
          setViewing(null);
          // Giữ văn bản đang chọn trên URL: quay lại từ trang soạn thảo đúng tab
          router.replace(legalPaths.list(legalDocumentByType(t).slug), { scroll: false });
        }}
      >
        <TabPanel value={type} className={styles.tabContent}>
          <StatusSummary overview={overview} loading={query.isPending} />
          <FilterPanel
            {...view.filterPanel}
            search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm phiên bản, tóm tắt" }}
          />
          <DataTable
            {...view.table}
            label={`Bản nháp và phiên bản – ${document.label}`}
            columns={columns}
            getRowId={(r) => r.id}
            loading={query.isPending}
            error={loadError ? { message: loadError, onRetry: () => query.refetch() } : undefined}
            empty={{
              title: "Chưa có phiên bản nào",
              description: "Soạn và đăng phiên bản đầu tiên để app hiện văn bản này khi đăng ký.",
              action: createButton,
            }}
            onRowClick={(r) => (r.kind === "draft" ? editDraft(r.draft) : setViewing(r.version))}
            rowActions={rowActions}
          />
          <Pagination {...view.pagination} />
        </TabPanel>
      </Tabs>

      {viewing && (
        <VersionDetail
          version={viewing}
          documentLabel={document.label}
          onClose={() => setViewing(null)}
        />
      )}

      {pending && confirm && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) =>
            !open && !cancel.isPending && !deleteDraft.isPending && setPending(null)
          }
          title={confirm.title}
          description={confirm.body}
          cancelLabel={confirm.cancel}
          confirmLabel={confirm.confirm}
          loading={cancel.isPending || deleteDraft.isPending}
          onConfirm={() =>
            pending.kind === "cancel"
              ? cancel.mutate(pending.version)
              : deleteDraft.mutate(pending.draft)
          }
        />
      )}
    </>
  );
}

/**
 * Trạng thái hiện tại của văn bản, đọc nhanh không cần dò bảng: phiên bản đang hiệu lực (kèm link
 * trang công khai), phiên bản sắp hiệu lực, số bản nháp.
 */
function StatusSummary({
  overview,
  loading,
}: {
  overview: LegalDocumentOverview | undefined;
  loading: boolean;
}) {
  if (loading || !overview) return <StatCardGroup loading />;
  const active = overview.versions.find((v) => v.status === "ACTIVE");
  const scheduled = overview.versions.find((v) => v.status === "SCHEDULED");
  const publicPath = PUBLIC_LEGAL_DOCUMENTS[overview.type].path;
  return (
    <StatCardGroup>
      <StatCard
        icon="check"
        tone="success"
        label="Đang hiệu lực"
        value={active?.versionLabel ?? null}
        emptyText="Chưa có"
        meta={
          active && (
            <>
              <span>từ {formatVnDateTime(active.effectiveAt)}</span>
              <Link href={publicPath} target="_blank" rel="noopener" className={styles.statusLink}>
                Xem trang công khai
                <Icon name="external-link" size={16} />
              </Link>
            </>
          )
        }
      />
      <StatCard
        icon="clock"
        tone="info"
        label="Sắp hiệu lực"
        value={scheduled?.versionLabel ?? null}
        emptyText="Không có"
        meta={scheduled && <span>lúc {formatVnDateTime(scheduled.effectiveAt)}</span>}
      />
      <StatCard
        icon="edit"
        tone="action"
        label="Bản nháp"
        value={formatNumber(overview.drafts.length)}
      />
    </StatCardGroup>
  );
}
