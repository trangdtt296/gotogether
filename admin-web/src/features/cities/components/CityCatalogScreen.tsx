"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import dynamic from "next/dynamic";
import { useRef, useState } from "react";
import { DataTable, type Column, type RowAction } from "@/components/data";
import { PageHeader } from "@/components/layout";
import {
  Badge,
  Button,
  Card,
  ConfirmDialog,
  EmptyState,
  Icon,
  Skeleton,
  toast,
} from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { formatNumber } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { CITY_MSG, cityConfirm, cityMsg } from "@/features/cities/messages";
import { parseBoundaryGeoJson } from "@/features/cities/geojson";
import {
  CITY_STATUS,
  cityQueryKeys,
  countPoints,
  GEOJSON_MAX_BYTES,
  type City,
  type CityDetail,
  type MultiPolygonCoordinates,
} from "@/features/cities/types";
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

/** Thao tác đang chờ xác nhận. */
type Pending =
  | { kind: "save" } // MSG-A18-01
  | { kind: "delete"; city: City } // MSG-A18-07
  | { kind: "discard"; next: () => void }; // MSG-A18-11

/**
 * ADM-18 Danh mục: bảng thành phố (trái) và vùng địa lý của thành phố đang chọn (phải). Vai trò
 * Quản trị sửa được; Nội dung chỉ xem (ADM-18:VIEW). Không còn danh mục trường / khu vực (QĐ-01).
 */
export function CityCatalogScreen() {
  const queryClient = useQueryClient();
  const canEdit = useCan("ADM-18");
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [form, setForm] = useState<CityFormMode | null>(null);
  const [pending, setPending] = useState<Pending | null>(null);
  /** Vùng đang sửa chưa lưu; `undefined` = chưa đổi gì so với máy chủ. */
  const [draft, setDraft] = useState<MultiPolygonCoordinates | null | undefined>(undefined);
  /** Đổi để dựng lại bản đồ (đổi thành phố, tải tệp, hoàn tác, đã lưu). */
  const [mapVersion, setMapVersion] = useState(0);
  const [redrawSignal, setRedrawSignal] = useState(0);
  const [boundaryError, setBoundaryError] = useState<string | null>(null);
  const fileRef = useRef<HTMLInputElement>(null);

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
  const dirty = draft !== undefined;
  const shownBoundary = dirty ? draft : (city?.boundary ?? null);

  const refreshList = () => queryClient.invalidateQueries({ queryKey: cityQueryKeys.list });

  const resetEditor = () => {
    setDraft(undefined);
    setBoundaryError(null);
    setMapVersion((v) => v + 1);
  };

  /** Rời vùng đang sửa dở thì hỏi trước (MSG-A18-11). */
  const guard = (next: () => void) => {
    if (dirty) setPending({ kind: "discard", next });
    else next();
  };

  const selectCity = (id: number) => {
    if (id === activeId) return;
    guard(() => {
      setSelectedId(id);
      resetEditor();
    });
  };

  // AC-01: lưu vùng sau khi xác nhận MSG-A18-01
  const saveBoundary = useMutation({
    mutationFn: (v: { id: number; coordinates: MultiPolygonCoordinates }) =>
      unwrap(
        api.PUT("/admin/cities/{id}/boundary", {
          params: { path: { id: v.id } },
          body: { coordinates: v.coordinates },
        }),
      ),
    onSuccess: (saved) => {
      setPending(null);
      queryClient.setQueryData(cityQueryKeys.detail(saved.id), saved);
      resetEditor();
      toast({ tone: "success", title: cityMsg("saved", { "thành phố": saved.name }) }); // MSG-A18-09
      void refreshList();
    },
    onError: (error) => {
      setPending(null);
      // V-01 / BR-01: MSG-A18-02 dòng lỗi dưới bản đồ, giữ vùng đang vẽ để sửa tiếp
      if (isBusinessError(error)) {
        setBoundaryError(
          error.code === CITY_MSG.invalidBoundary
            ? cityMsg("invalidBoundary", { "thành phố khác": "thành phố khác", ...error.params })
            : (error.displayMessage ?? error.message),
        );
      }
    },
  });

  // BR-02: chỉ xóa được thành phố chưa có nhóm, nhiệm vụ, người chơi
  const deleteCity = useMutation({
    mutationFn: (c: City) =>
      unwrap(api.DELETE("/admin/cities/{id}", { params: { path: { id: c.id } } })),
    onSuccess: (_, c) => {
      setPending(null);
      toast({ tone: "success", title: cityMsg("deleted", { "thành phố": c.name }) }); // MSG-A18-10
      if (c.id === activeId) {
        setSelectedId(null);
        resetEditor();
      }
      void refreshList();
    },
    onError: (error, c) => {
      setPending(null);
      if (isBusinessError(error)) {
        // MSG-A18-08: vừa có nhóm / nhiệm vụ / người chơi ở nơi khác
        toast({
          tone: "danger",
          title: error.displayMessage ?? cityMsg("cannotDelete", { "thành phố": c.name }),
        });
        void refreshList();
      }
    },
  });

  const onFile = async (file: File | undefined) => {
    if (fileRef.current) fileRef.current.value = "";
    if (!file) return;
    // STT 3: tệp ≤ 5 MB, có đa giác (MSG-A18-12)
    const coordinates =
      file.size <= GEOJSON_MAX_BYTES ? parseBoundaryGeoJson(await file.text()) : null;
    if (!coordinates) {
      setBoundaryError(cityMsg("invalidFile"));
      return;
    }
    setBoundaryError(null);
    setDraft(coordinates);
    setMapVersion((v) => v + 1);
  };

  const rowActions = (c: City): RowAction[] => {
    const actions: RowAction[] = [
      {
        key: "edit",
        label: "Sửa",
        icon: "edit",
        onSelect: () => guard(() => setForm({ kind: "edit", city: c })),
      },
    ];
    // AT-01, BR-02: đã có nhóm / nhiệm vụ / người chơi thì không có nút Xóa, chỉ Tạm ẩn
    if (c.deletable) {
      actions.push({
        key: "delete",
        label: "Xóa",
        icon: "trash",
        tone: "danger",
        onSelect: () => setPending({ kind: "delete", city: c }),
      });
    }
    return actions;
  };

  const columns: Column<City>[] = [
    {
      key: "name",
      header: "Tên",
      cell: (c) => (
        <span className={styles.nameCell}>
          {c.name}
          {!c.hasBoundary && (
            <span className={styles.noBoundary} title="Chưa có vùng địa lý">
              <Icon name="warning" size={16} />
              Chưa có vùng
            </span>
          )}
        </span>
      ),
    },
    { key: "shortName", header: "Tên ngắn", width: 88, cell: (c) => c.shortName },
    { key: "sortOrder", header: "Thứ tự", numeric: true, width: 72, cell: (c) => c.sortOrder },
    {
      key: "status",
      header: "Trạng thái",
      width: 140,
      cell: (c) => <Badge tone={CITY_STATUS[c.status].tone}>{CITY_STATUS[c.status].label}</Badge>,
    },
    {
      key: "missions",
      header: "Nhiệm vụ",
      numeric: true,
      width: 88,
      cell: (c) => formatNumber(c.missionCount),
    },
    {
      key: "groups",
      header: "Nhóm",
      numeric: true,
      width: 80,
      cell: (c) => formatNumber(c.groupCount),
    },
  ];

  const loadError =
    list.error &&
    (list.error instanceof ApiError && list.error.displayMessage
      ? list.error.displayMessage
      : requireMsg(COMMON_MSG.serverBusy).body);

  const nextSortOrder = (cities ?? []).reduce((max, c) => Math.max(max, c.sortOrder), 0) + 1;
  const addButton = canEdit && (
    <Button
      icon="plus"
      variant="secondary"
      onClick={() => guard(() => setForm({ kind: "create", nextSortOrder }))}
    >
      Thêm thành phố
    </Button>
  );

  const confirm =
    pending?.kind === "save" && city
      ? cityConfirm("confirmSaveBoundary", { "thành phố": city.name })
      : pending?.kind === "delete"
        ? cityConfirm("confirmDelete", { "thành phố": pending.city.name })
        : pending?.kind === "discard" && city
          ? cityConfirm("confirmDiscard", { "thành phố": city.name })
          : null;

  return (
    <>
      <PageHeader
        title="Danh mục thành phố"
        description="Thành phố và vùng địa lý dùng để xác định thành phố người chơi đang ở và check-in nhiệm vụ Tự do trong thành phố."
        actions={addButton}
      />
      <div className={styles.layout}>
        <DataTable
          label="Thành phố"
          columns={columns}
          rows={cities}
          getRowId={(c) => String(c.id)}
          loading={list.isPending}
          error={loadError ? { message: loadError, onRetry: () => list.refetch() } : undefined}
          empty={{
            title: "Chưa có thành phố nào",
            description: "Thêm thành phố đầu tiên rồi vẽ vùng địa lý của thành phố đó.",
            action: addButton,
          }}
          activeRowId={activeId != null ? String(activeId) : undefined}
          onRowClick={(c) => selectCity(c.id)}
          rowActions={canEdit ? rowActions : undefined}
        />

        <BoundaryCard
          city={city}
          selected={selected}
          loading={detail.isPending && activeId != null}
          canEdit={canEdit}
          boundary={shownBoundary}
          dirty={dirty}
          error={boundaryError}
          saving={saveBoundary.isPending}
          map={
            city && (
              <CityBoundaryMap
                key={`${city.id}-${mapVersion}`}
                initial={shownBoundary}
                editable={canEdit}
                redrawSignal={redrawSignal}
                label={`Bản đồ vùng địa lý ${city.name}`}
                onChange={(b) => {
                  setDraft(b);
                  setBoundaryError(null);
                }}
              />
            )
          }
          onRedraw={() => setRedrawSignal((n) => n + 1)}
          onUpload={() => fileRef.current?.click()}
          onReset={resetEditor}
          onSave={() => setPending({ kind: "save" })}
        />
        <input
          ref={fileRef}
          type="file"
          accept=".geojson,.json,application/geo+json,application/json"
          hidden
          onChange={(e) => void onFile(e.target.files?.[0])}
        />
      </div>

      {form && (
        <CityFormDrawer
          mode={form}
          onClose={() => setForm(null)}
          onSaved={(saved) => {
            setForm(null);
            queryClient.setQueryData(cityQueryKeys.detail(saved.id), saved);
            void refreshList();
            if (saved.id !== activeId) {
              setSelectedId(saved.id);
              resetEditor();
            }
          }}
        />
      )}

      {pending && confirm && (
        <ConfirmDialog
          open
          destructive={pending.kind !== "save"}
          onOpenChange={(open) =>
            !open && !saveBoundary.isPending && !deleteCity.isPending && setPending(null)
          }
          title={confirm.title}
          description={confirm.body}
          cancelLabel={confirm.cancel}
          confirmLabel={confirm.confirm}
          loading={saveBoundary.isPending || deleteCity.isPending}
          onConfirm={() => {
            if (pending.kind === "save" && city && draft) {
              saveBoundary.mutate({ id: city.id, coordinates: draft });
            } else if (pending.kind === "delete") {
              deleteCity.mutate(pending.city);
            } else if (pending.kind === "discard") {
              setPending(null);
              resetEditor();
              pending.next();
            }
          }}
        />
      )}
    </>
  );
}

/** Thẻ "Vùng địa lý – {thành phố}": bản đồ, công cụ vẽ / tải tệp, dòng lỗi, Lưu. */
function BoundaryCard(props: {
  city: CityDetail | undefined;
  selected: City | null;
  loading: boolean;
  canEdit: boolean;
  boundary: MultiPolygonCoordinates | null;
  dirty: boolean;
  error: string | null;
  saving: boolean;
  map: React.ReactNode;
  onRedraw: () => void;
  onUpload: () => void;
  onReset: () => void;
  onSave: () => void;
}) {
  const { city, selected, loading, canEdit, boundary, dirty, error, saving } = props;
  if (!selected && !loading) {
    return (
      <Card title="Vùng địa lý">
        <EmptyState
          icon="pin"
          title="Chọn một thành phố"
          description="Bấm một dòng trong bảng để xem và sửa vùng địa lý."
        />
      </Card>
    );
  }
  const name = city?.name ?? selected?.name ?? "";
  const points = countPoints(boundary);
  return (
    <Card
      title={`Vùng địa lý – ${name}`}
      className={styles.boundaryCard}
      actions={
        canEdit && (
          <>
            {dirty && (
              <Button variant="ghost" onClick={props.onReset} disabled={saving}>
                Hoàn tác
              </Button>
            )}
            {/* AC-01: chỉ bấm được khi có vùng mới chưa lưu */}
            <Button onClick={props.onSave} disabled={!dirty || !boundary} loading={saving}>
              Lưu
            </Button>
          </>
        )
      }
    >
      <div className={styles.boundaryBody}>
        <div className={styles.mapFrame}>
          {loading || !city ? <Skeleton width="100%" height="100%" /> : props.map}
          {city && !boundary && (
            <div className={styles.mapHint} role="note">
              {canEdit
                ? "Chưa có vùng. Bấm “Vẽ lại đa giác” rồi bấm từng đỉnh trên bản đồ, bấm lại đỉnh đầu để khép vùng; hoặc tải tệp GeoJSON."
                : "Thành phố chưa có vùng địa lý."}
            </div>
          )}
        </div>
        {error && (
          <p className={styles.boundaryError} role="alert">
            <Icon name="warning" size={16} />
            {error}
          </p>
        )}
        <div className={styles.toolbar}>
          {canEdit && (
            <>
              <Button variant="secondary" size="sm" icon="edit" onClick={props.onRedraw}>
                Vẽ lại đa giác
              </Button>
              <Button variant="secondary" size="sm" icon="plus" onClick={props.onUpload}>
                Tải GeoJSON (≤ 5 MB)
              </Button>
            </>
          )}
          <span className={styles.muted}>
            {formatNumber(points)} điểm · dùng cho nhiệm vụ Tự do trong thành phố
            {dirty && <span className={styles.unsaved}> · Chưa lưu</span>}
          </span>
        </div>
      </div>
    </Card>
  );
}
