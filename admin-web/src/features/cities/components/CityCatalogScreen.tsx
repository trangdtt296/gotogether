"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import dynamic from "next/dynamic";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  DataTable,
  Pagination,
  FilterPanel,
  useClientTable,
  type Column,
  type RowAction,
} from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Button, Card, ConfirmDialog, EmptyState, Skeleton, toast } from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { formatNumber } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { cityConfirm, cityMsg } from "@/features/cities/messages";
import { cityQueryKeys, type City, type CityDetail } from "@/features/cities/types";
import { CityFormDrawer, type CityFormMode } from "./CityFormDrawer";
import styles from "./cities.module.css";

// Leaflet đọc `window` khi nạp: chỉ chạy ở trình duyệt
const CityBoundaryMap = dynamic(() => import("./CityBoundaryMap"), {
  ssr: false,
  loading: () => <div className={styles.map} aria-busy />,
});

/** Lỗi nghiệp vụ (4xx trừ 401 / 403): mất mạng, 5xx, hết phiên, thiếu quyền đã báo chung. */
const isBusinessError = (error: unknown): error is ApiError =>
  error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status);

/**
 * ADM-18 Danh mục: bảng thành phố và ranh giới tỉnh của thành phố đang chọn. Vai trò Quản trị sửa
 * được; Nội dung chỉ xem (ADM-18:VIEW). Không còn danh mục trường / khu vực (QĐ-01).
 */
export function CityCatalogScreen() {
  const queryClient = useQueryClient();
  const canEdit = useCan("ADM-18");
  const canSeeLog = useCan("ADM-25");
  const router = useRouter();
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [form, setForm] = useState<CityFormMode | null>(null);
  const [deleting, setDeleting] = useState<City | null>(null);

  const list = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });
  const cities = list.data;
  const activeId = selectedId ?? cities?.[0]?.id ?? null;
  const selected = cities?.find((c) => c.id === activeId) ?? null;

  const detail = useQuery({
    queryKey: cityQueryKeys.detail(activeId ?? 0),
    queryFn: () => unwrap(api.GET("/admin/cities/{id}", { params: { path: { id: activeId! } } })),
    enabled: activeId != null,
  });
  const city = detail.data;

  const refreshList = () => {
    void queryClient.invalidateQueries({ queryKey: cityQueryKeys.list });
    void queryClient.invalidateQueries({ queryKey: cityQueryKeys.provinces });
  };

  // BR-02: chỉ xóa được thành phố chưa có nhóm, nhiệm vụ, người chơi
  const deleteCity = useMutation({
    mutationFn: (c: City) =>
      unwrap(api.DELETE("/admin/cities/{id}", { params: { path: { id: c.id } } })),
    onSuccess: (_, c) => {
      setDeleting(null);
      toast({ tone: "success", title: cityMsg("deleted", { "thành phố": c.name }) }); // MSG-A18-10
      if (c.id === activeId) {
        setSelectedId(null);
      }
      refreshList();
    },
    onError: (error, c) => {
      setDeleting(null);
      if (isBusinessError(error)) {
        // MSG-A18-08: vừa có nhóm / nhiệm vụ / người chơi ở nơi khác
        toast({
          tone: "danger",
          title: error.displayMessage ?? cityMsg("cannotDelete", { "thành phố": c.name }),
        });
        refreshList();
      }
    },
  });

  const rowActions = (c: City): RowAction[] => {
    const actions: RowAction[] = [
      {
        key: "edit",
        label: "Sửa",
        icon: "edit",
        onSelect: () => setForm({ kind: "edit", city: c }),
      },
    ];
    // ADM-25 A1
    if (canSeeLog) {
      actions.push({
        key: "log",
        label: "Xem nhật ký",
        icon: "clock",
        onSelect: () => router.push(auditLogHref("CITY", c.id)),
      });
    }
    // AT-01, BR-02: đã có nhóm / nhiệm vụ / người chơi thì không có nút Xóa
    if (c.deletable) {
      actions.push({
        key: "delete",
        label: "Xóa",
        icon: "trash",
        tone: "danger",
        onSelect: () => setDeleting(c),
      });
    }
    return actions;
  };

  const columns: Column<City>[] = [
    { key: "name", sortValue: (c) => c.name, header: "Tên", cell: (c) => c.name },
    {
      key: "province",
      sortValue: (c) => c.provinceName,
      header: "Tỉnh / thành",
      cell: (c) => c.provinceName ?? "—",
    },
    {
      key: "shortName",
      sortValue: (c) => c.shortName,
      header: "Tên ngắn",
      width: 130,
      cell: (c) => c.shortName,
    },
    {
      key: "sortOrder",
      sortValue: (c) => c.sortOrder,
      header: "Thứ tự",
      numeric: true,
      width: 110,
      cell: (c) => c.sortOrder,
    },
    {
      key: "missions",
      sortValue: (c) => c.missionCount,
      header: "Nhiệm vụ",
      numeric: true,
      width: 130,
      cell: (c) => formatNumber(c.missionCount),
    },
    {
      key: "groups",
      sortValue: (c) => c.groupCount,
      header: "Nhóm",
      numeric: true,
      width: 110,
      cell: (c) => formatNumber(c.groupCount),
    },
  ];

  const hasOptions = [
    { value: "yes", label: "Đã có" },
    { value: "no", label: "Chưa có" },
  ];
  const view = useClientTable(cities, {
    columns,
    searchText: (c) => `${c.name} ${c.shortName} ${c.provinceName ?? ""}`,
    filters: [
      {
        key: "missions",
        label: "Nhiệm vụ",
        options: hasOptions,
        match: (c, v) => c.missionCount > 0 === (v === "yes"),
      },
      {
        key: "groups",
        label: "Nhóm",
        options: hasOptions,
        match: (c, v) => c.groupCount > 0 === (v === "yes"),
      },
    ],
  });

  const loadError =
    list.error &&
    (list.error instanceof ApiError && list.error.displayMessage
      ? list.error.displayMessage
      : requireMsg(COMMON_MSG.serverBusy).body);

  const nextSortOrder = (cities ?? []).reduce((max, c) => Math.max(max, c.sortOrder), 0) + 1;
  const addButton = canEdit && (
    <Button icon="plus" onClick={() => setForm({ kind: "create", nextSortOrder })}>
      Thêm thành phố
    </Button>
  );

  const confirm = deleting && cityConfirm("confirmDelete", { "thành phố": deleting.name });

  return (
    <>
      <PageHeader
        title="Danh mục thành phố"
        description="Thành phố và ranh giới tỉnh dùng để xác định thành phố người chơi đang ở và check-in nhiệm vụ Tự do trong thành phố."
        actions={addButton}
      />
      <div className={styles.layout}>
        <div className={styles.tableArea}>
          <FilterPanel
            {...view.filterPanel}
            search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm thành phố, tỉnh" }}
          />
          <DataTable
            {...view.table}
            label="Thành phố"
            columns={columns}
            getRowId={(c) => String(c.id)}
            loading={list.isPending}
            error={loadError ? { message: loadError, onRetry: () => list.refetch() } : undefined}
            empty={{
              title: "Chưa có thành phố nào",
              description: "Thêm thành phố đầu tiên và chọn tỉnh / thành tương ứng.",
              action: addButton,
            }}
            activeRowId={activeId != null ? String(activeId) : undefined}
            onRowClick={(c) => setSelectedId(c.id)}
            rowActions={canEdit ? rowActions : undefined}
          />
          <Pagination {...view.pagination} />
        </div>

        <BoundaryCard
          city={city}
          selected={selected}
          loading={detail.isPending && activeId != null}
        />
      </div>

      {form && (
        <CityFormDrawer
          mode={form}
          onClose={() => setForm(null)}
          onSaved={(saved) => {
            setForm(null);
            queryClient.setQueryData(cityQueryKeys.detail(saved.id), saved);
            refreshList();
            setSelectedId(saved.id);
          }}
        />
      )}

      {deleting && confirm && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !deleteCity.isPending && setDeleting(null)}
          title={confirm.title}
          description={confirm.body}
          cancelLabel={confirm.cancel}
          confirmLabel={confirm.confirm}
          loading={deleteCity.isPending}
          onConfirm={() => deleteCity.mutate(deleting)}
        />
      )}
    </>
  );
}

/** Thẻ "Vùng địa lý – {thành phố}": bản đồ ranh giới tỉnh (chỉ xem; đổi tỉnh ở "Sửa"). */
function BoundaryCard({
  city,
  selected,
  loading,
}: {
  city: CityDetail | undefined;
  selected: City | null;
  loading: boolean;
}) {
  if (!selected && !loading) {
    return (
      <Card title="Vùng địa lý">
        <EmptyState
          icon="pin"
          title="Chọn một thành phố"
          description="Bấm một dòng trong bảng để xem vùng địa lý."
        />
      </Card>
    );
  }
  return (
    <Card
      title={`Vùng địa lý – ${city?.name ?? selected?.name ?? ""}`}
      className={styles.boundaryCard}
    >
      <div className={styles.boundaryBody}>
        <div className={styles.mapFrame}>
          {loading || !city ? (
            <Skeleton width="100%" height="100%" />
          ) : (
            <CityBoundaryMap
              key={`${city.id}-${city.provinceCode}`}
              boundary={city.boundary ?? null}
              label={`Bản đồ vùng địa lý ${city.name}`}
            />
          )}
        </div>
        <span className={styles.muted}>
          {city?.provinceName
            ? `Ranh giới ${city.provinceName} · dùng cho nhiệm vụ Tự do trong thành phố`
            : "Chưa gán tỉnh / thành. Bấm “Sửa” để chọn."}
        </span>
      </div>
    </Card>
  );
}
