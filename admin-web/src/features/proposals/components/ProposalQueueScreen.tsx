"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { DataTable, FilterPanel, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge } from "@/components/ui";
import { cityQueryKeys } from "@/features/cities/types";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { ApiError, errorMessageOf, NetworkError } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { requireMsg } from "@/lib/messages";
import styles from "./proposals.module.css";

type Proposal = Schema<"AdminProposal">;

const FILTER_KEYS = ["q", "status", "cityId", "from", "to"] as const;

const FILTER_LABELS: Record<(typeof FILTER_KEYS)[number], string> = {
  q: "Từ khóa",
  status: "Trạng thái",
  cityId: "Thành phố",
  from: "Gửi từ ngày",
  to: "Đến ngày",
};

// BR-01: đúng 5 trạng thái của QĐ-58
const STATUS = {
  SUBMITTED: { label: "Đã gửi", tone: "info" },
  NEEDS_INFO: { label: "Cần bổ sung", tone: "warning" },
  APPROVED: { label: "Đã duyệt", tone: "success" },
  SCHEDULED: { label: "Đã lên lịch", tone: "success" },
  REJECTED: { label: "Từ chối", tone: "neutral" },
} as const;

/** Mặc định "Đã gửi" (luồng chính 2); "ALL" là mọi trạng thái. */
const DEFAULT_STATUS = "SUBMITTED";

const STATUS_OPTIONS = [
  { value: "ALL", label: "Tất cả" },
  ...Object.entries(STATUS).map(([value, { label }]) => ({ value, label })),
];

/** MSG-A06-01 / MSG-A06-02 (E1). */
const loadMessage = (error: unknown) => {
  if (error instanceof NetworkError) return requireMsg("MSG-A06-01").body;
  if (error instanceof ApiError && error.status >= 500) return requireMsg("MSG-A06-02").body;
  return errorMessageOf(error);
};

/** ADM-06 Hàng chờ đề xuất: bảng cũ nhất trên cùng, lọc / tìm trên URL. */
export function ProposalQueueScreen() {
  const router = useRouter();
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;

  const query = {
    q: filters.q,
    status: filters.status as keyof typeof STATUS | "ALL" | undefined,
    cityId: filters.cityId ? Number(filters.cityId) : undefined,
    from: filters.from,
    to: filters.to,
  };
  const proposals = useQuery({
    queryKey: ["admin", "proposals", query, page, pageSize],
    queryFn: () =>
      unwrap(api.GET("/admin/proposals", { params: { query: { ...query, page, size: pageSize } } })),
    placeholderData: keepPreviousData,
    // BR-03: cờ "đang được xem" đổi theo người khác nên luôn lấy lại khi mở trang
    staleTime: 0,
  });
  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });
  const cityOptions = (cities.data ?? []).map((c) => ({ value: String(c.id), label: c.name }));

  const columns: Column<Proposal>[] = [
    {
      key: "title",
      header: "Tên đề xuất",
      cell: (p) => (
        <>
          <span className={styles.title} title={p.title}>
            {p.title}
          </span>
          {/* BR-03 */}
          {p.viewerName && <span className={styles.viewer}>Đang được {p.viewerName} xem</span>}
        </>
      ),
    },
    { key: "city", header: "Thành phố", width: 130, cell: (p) => p.cityName },
    { key: "sender", header: "Người gửi", width: 170, cell: (p) => p.senderName },
    { key: "sentAt", header: "Gửi lúc", width: 160, cell: (p) => formatVnDateTime(p.sentAt) },
    {
      key: "status",
      header: "Trạng thái",
      width: 150,
      cell: (p) => <Badge tone={STATUS[p.status].tone}>{STATUS[p.status].label}</Badge>,
    },
    { key: "resubmits", header: "Lần gửi lại", width: 110, cell: (p) => p.resubmitCount },
    {
      key: "warning",
      header: "Cảnh báo",
      width: 150,
      cell: (p) => p.possibleDuplicate && <Badge tone="warning">Có thể trùng</Badge>,
    },
  ];

  return (
    <>
      <PageHeader
        title="Hàng chờ đề xuất"
        description="Đề xuất nhiệm vụ của người chơi, cũ nhất trên cùng."
      />
      <div className={styles.stack}>
        <FilterPanel
          search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm theo tên đề xuất, người gửi" }}
          values={filters as Record<string, string>}
          onApply={(next) =>
            // Giá trị mặc định không cần ghi lên URL
            list.setFilters(next.status === DEFAULT_STATUS ? { ...next, status: "" } : next)
          }
          fields={[
            {
              key: "status",
              label: FILTER_LABELS.status,
              options: STATUS_OPTIONS,
              defaultValue: DEFAULT_STATUS,
            },
            { key: "cityId", label: FILTER_LABELS.cityId, options: cityOptions },
            { key: "from", label: FILTER_LABELS.from, type: "date" },
            { key: "to", label: FILTER_LABELS.to, type: "date" },
          ]}
        />
        <DataTable
          label="Hàng chờ đề xuất"
          columns={columns}
          rows={proposals.data?.items}
          getRowId={(p) => String(p.id)}
          loading={proposals.isLoading}
          error={
            proposals.error
              ? { message: loadMessage(proposals.error), onRetry: () => proposals.refetch() }
              : undefined
          }
          empty={{
            title: "Không có đề xuất nào đang chờ",
            description: "Đề xuất người chơi gửi từ app sẽ hiện ở đây.",
          }}
          activeFilters={list.activeFilterLabels(FILTER_LABELS, (name, value) => {
            const options =
              name === "cityId" ? cityOptions : name === "status" ? STATUS_OPTIONS : [];
            return options.find((o) => o.value === value)?.label ?? value;
          })}
          onClearFilters={list.clearFilters}
          // AC-01
          onRowClick={(p) => router.push(`/proposals/${p.id}`)}
        />
        <Pagination
          page={page}
          pageSize={pageSize}
          total={proposals.data?.totalItems ?? 0}
          onPageChange={list.setPage}
          onPageSizeChange={list.setPageSize}
        />
      </div>
    </>
  );
}
