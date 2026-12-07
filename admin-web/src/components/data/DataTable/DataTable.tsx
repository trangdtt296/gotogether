"use client";

import { Banner, Button, Checkbox, EmptyState, Skeleton, type IconName } from "@/components/ui";
import { DATA_TEXT } from "@/components/data/texts";
import styles from "./DataTable.module.css";

export interface Column<T> {
  key: string;
  header: string;
  cell: (row: T) => React.ReactNode;
  /** Cột số: căn phải + tabular-nums. */
  numeric?: boolean;
  /** Cột mã / ID: admin-mono. */
  mono?: boolean;
  width?: number | string;
}

/** Một thao tác trên dòng (cột "Thao tác" cuối bảng). */
export interface RowAction {
  key: string;
  label: string;
  icon?: IconName;
  /** danger: thao tác xóa / hủy (vẫn phải qua ConfirmDialog). */
  tone?: "default" | "danger";
  disabled?: boolean;
  onSelect: () => void;
}

export interface DataTableProps<T> {
  /** Tên bảng cho trình đọc màn hình. */
  label: string;
  columns: Column<T>[];
  rows: T[] | undefined;
  getRowId: (row: T) => string;
  loading?: boolean;
  /** Lỗi tải: banner danger + Thử lại (không dùng EmptyState). */
  error?: { message: React.ReactNode; onRetry: () => void };
  /** Chưa có dữ liệu – nên có nút tạo. */
  empty: { title: string; description: React.ReactNode; action?: React.ReactNode };
  /** Bộ lọc đang bật (nhãn) – để phân biệt "không có kết quả" với "chưa có dữ liệu". */
  activeFilters?: string[];
  /** Câu "không có kết quả" riêng của màn (MSG, vd MSG-A16-03); không có thì dùng câu chung. */
  noResultMessage?: string;
  onClearFilters?: () => void;
  /** Chọn nhiều: checkbox cột đầu + thanh hành động "Đã chọn N". */
  selectedIds?: ReadonlySet<string>;
  onSelectionChange?: (ids: Set<string>) => void;
  bulkActions?: React.ReactNode;
  /** Mở chi tiết (chuột hoặc Enter). */
  onRowClick?: (row: T) => void;
  /** Dòng đang mở chi tiết bên cạnh bảng (bố cục danh sách + chi tiết): tô nền, `aria-current`. */
  activeRowId?: string;
  /**
   * Thao tác của từng dòng, theo trạng thái của dòng: hiện thành cột "Thao tác" dính bên phải.
   * Bấm thao tác không mở chi tiết dòng.
   */
  rowActions?: (row: T) => RowAction[];
}

const LOADING_ROWS = 6;

/**
 * Bảng dữ liệu Web admin (design system · DataTable): header dính nền surface-sunken, hàng cao 44,
 * chữ admin-table, không xuống dòng. Đủ 5 trạng thái: data · loading · empty · no-result · error.
 * Sắp xếp / lọc / phân trang làm ở API (giữ bộ lọc trên URL); phân trang dùng `<Pagination>`.
 */
export function DataTable<T>(props: DataTableProps<T>) {
  const { label, columns, rows, getRowId, loading, error, empty, activeFilters = [] } = props;
  const { noResultMessage, onClearFilters, selectedIds, onSelectionChange, bulkActions } = props;
  const { onRowClick, rowActions, activeRowId } = props;
  const selectable = Boolean(selectedIds && onSelectionChange);
  const ids = rows?.map(getRowId) ?? [];
  const allSelected = selectable && ids.length > 0 && ids.every((id) => selectedIds!.has(id));

  if (error) {
    return (
      <Banner
        tone="danger"
        action={
          <Button variant="secondary" onClick={error.onRetry}>
            {DATA_TEXT.retry}
          </Button>
        }
      >
        {error.message}
      </Banner>
    );
  }
  if (!loading && rows && rows.length === 0) {
    return activeFilters.length > 0 ? (
      <EmptyState
        icon="search"
        title={noResultMessage ?? DATA_TEXT.noResultTitle}
        description={DATA_TEXT.filteringBy(activeFilters)}
        action={
          onClearFilters && (
            <Button variant="secondary" onClick={onClearFilters}>
              {DATA_TEXT.clearFilters}
            </Button>
          )
        }
      />
    ) : (
      <EmptyState title={empty.title} description={empty.description} action={empty.action} />
    );
  }

  const toggle = (id: string) => {
    const next = new Set(selectedIds);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    onSelectionChange!(next);
  };

  return (
    <div className={styles.wrap}>
      <table className={styles.table} aria-label={label} aria-busy={loading || undefined}>
        <thead>
          <tr>
            {selectable && (
              <th className={styles.select}>
                <Checkbox
                  aria-label={DATA_TEXT.selectAll}
                  checked={allSelected}
                  onCheckedChange={(v) => onSelectionChange!(new Set(v ? ids : []))}
                />
              </th>
            )}
            {columns.map((c) => (
              <th
                key={c.key}
                style={{ width: c.width }}
                className={c.numeric ? styles.num : undefined}
              >
                {c.header}
              </th>
            ))}
            {rowActions && (
              <th className={styles.actions}>
                <span className={styles.actionsHeader}>{DATA_TEXT.actions}</span>
              </th>
            )}
          </tr>
        </thead>
        <tbody>
          {loading
            ? Array.from({ length: LOADING_ROWS }, (_, i) => (
                <tr key={i}>
                  {selectable && <td className={styles.select} />}
                  {columns.map((c) => (
                    <td key={c.key}>
                      <Skeleton width={c.numeric ? 48 : "70%"} height={12} />
                    </td>
                  ))}
                  {rowActions && <td className={styles.actions} />}
                </tr>
              ))
            : rows?.map((row) => {
                const id = getRowId(row);
                const selected = selectedIds?.has(id) ?? false;
                return (
                  <tr
                    key={id}
                    className={[
                      onRowClick ? styles.clickable : "",
                      selected ? styles.selected : "",
                      id === activeRowId ? styles.active : "",
                    ].join(" ")}
                    aria-current={id === activeRowId ? "true" : undefined}
                    tabIndex={onRowClick ? 0 : undefined}
                    aria-selected={selectable ? selected : undefined}
                    onClick={onRowClick ? () => onRowClick(row) : undefined}
                    onKeyDown={(e) => {
                      if (e.target !== e.currentTarget) return;
                      if (e.key === "Enter" && onRowClick) onRowClick(row);
                      if (e.key === " " && selectable) {
                        e.preventDefault();
                        toggle(id);
                      }
                    }}
                  >
                    {selectable && (
                      <td className={styles.select} onClick={(e) => e.stopPropagation()}>
                        <Checkbox
                          aria-label={DATA_TEXT.selectRow}
                          checked={selected}
                          onCheckedChange={() => toggle(id)}
                        />
                      </td>
                    )}
                    {columns.map((c) => (
                      <td
                        key={c.key}
                        className={[c.numeric ? styles.num : "", c.mono ? styles.mono : ""].join(
                          " ",
                        )}
                      >
                        {c.cell(row)}
                      </td>
                    ))}
                    {rowActions && (
                      <td
                        className={styles.actions}
                        // Bấm thao tác không mở chi tiết dòng (kể cả sự kiện từ hộp thoại qua portal)
                        onClick={(e) => e.stopPropagation()}
                        onKeyDown={(e) => e.stopPropagation()}
                      >
                        <div className={styles.actionList}>
                          {rowActions(row).map((a) => (
                            <Button
                              key={a.key}
                              variant="ghost"
                              size="sm"
                              icon={a.icon}
                              disabled={a.disabled}
                              className={a.tone === "danger" ? styles.dangerAction : undefined}
                              onClick={a.onSelect}
                            >
                              {a.label}
                            </Button>
                          ))}
                        </div>
                      </td>
                    )}
                  </tr>
                );
              })}
        </tbody>
      </table>
      {selectable && selectedIds!.size > 0 && (
        <div className={styles.bulkBar} role="region" aria-label={DATA_TEXT.bulkActions}>
          <strong>{DATA_TEXT.selected(selectedIds!.size)}</strong>
          <div className={styles.bulkActions}>{bulkActions}</div>
          <Button variant="ghost" size="sm" onClick={() => onSelectionChange!(new Set())}>
            {DATA_TEXT.clearSelection}
          </Button>
        </div>
      )}
    </div>
  );
}
