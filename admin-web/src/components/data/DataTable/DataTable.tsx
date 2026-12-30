"use client";

import { Button, Checkbox, EmptyState, Skeleton, type IconName } from "@/components/ui";
import { LoadError } from "@/components/data/LoadError/LoadError";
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
  /**
   * Độ rộng cố định (px, gồm lề và mũi tên sắp xếp). Cột không đặt thì chia đều phần còn lại.
   * Bảng không tự co giãn theo nội dung nên sắp xếp / đổi trang không làm cột xê dịch.
   */
  width?: number;
  /** Có thì bấm tiêu đề cột để sắp xếp (tăng → giảm → bỏ). */
  sortValue?: (row: T) => string | number | null | undefined;
}

export interface SortState {
  key: string;
  direction: "asc" | "desc";
}

/** Một thao tác trên dòng (thanh nổi bên phải, hiện khi trỏ vào dòng). */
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
  /** Đang tải kết quả mới (đổi bộ lọc, trang) mà vẫn hiện dòng cũ: vạch chạy ở đầu bảng, dòng mờ. */
  refreshing?: boolean;
  /** Lỗi tải khi chưa có dòng nào: khung LoadError + Thử lại (không dùng EmptyState). */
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
  /** Cột đang sắp xếp; việc sắp xếp do màn (hoặc API) làm. */
  sort?: SortState;
  onSortChange?: (sort: SortState | undefined) => void;
  /** Mở chi tiết (chuột hoặc Enter). */
  onRowClick?: (row: T) => void;
  /** Dòng đang mở chi tiết bên cạnh bảng (bố cục danh sách + chi tiết): tô nền, `aria-current`. */
  activeRowId?: string;
  /**
   * Thao tác của từng dòng, theo trạng thái của dòng. Không có cột riêng: thanh nút nổi ở mép phải
   * hiện khi trỏ vào dòng hoặc focus bằng bàn phím. Bấm thao tác không mở chi tiết dòng.
   */
  rowActions?: (row: T) => RowAction[];
}

const LOADING_ROWS = 6;

/** Màu của icon thao tác khi trỏ vào, theo ý nghĩa; `tone: "danger"` luôn là đỏ. */
const ACTION_HOVER_TONE: Partial<Record<IconName, "info" | "success" | "warning" | "danger">> = {
  edit: "info",
  eye: "info",
  "external-link": "info",
  plus: "success",
  copy: "success",
  image: "success",
  clock: "warning",
  leaderboard: "warning",
  trash: "danger",
  close: "danger",
};
/** Độ rộng tối thiểu của cột co giãn; hẹp hơn thì bảng cuộn ngang. */
const FLEX_COLUMN_MIN = 180;

function HeaderCell<T>({
  column,
  sort,
  onSortChange,
}: {
  column: Column<T>;
  sort?: SortState;
  onSortChange?: (sort: SortState | undefined) => void;
}) {
  const sortable = Boolean(column.sortValue && onSortChange);
  const direction = sort?.key === column.key ? sort.direction : undefined;
  const next = () =>
    onSortChange!(
      direction === "desc"
        ? undefined
        : { key: column.key, direction: direction === "asc" ? "desc" : "asc" },
    );
  return (
    <th
      style={{ width: column.width }}
      className={column.numeric ? styles.num : undefined}
      aria-sort={direction && (direction === "asc" ? "ascending" : "descending")}
    >
      {sortable ? (
        <button type="button" className={styles.sortButton} onClick={next}>
          {column.header}
          <span className={direction ? styles.sorted : styles.unsorted} aria-hidden>
            {direction === "asc" ? "↑" : direction === "desc" ? "↓" : "↕"}
          </span>
        </button>
      ) : (
        column.header
      )}
    </th>
  );
}

/**
 * Bảng dữ liệu Web admin (design system · DataTable): header dính nền surface-sunken, hàng cao 56,
 * chữ admin-table, không xuống dòng. Đủ 5 trạng thái: data · loading · empty · no-result · error.
 * Sắp xếp / lọc / phân trang làm ở API (giữ bộ lọc trên URL); phân trang dùng `<Pagination>`.
 */
export function DataTable<T>(props: DataTableProps<T>) {
  const {
    label,
    columns,
    rows,
    getRowId,
    loading,
    refreshing,
    error,
    empty,
    activeFilters = [],
  } = props;
  const { noResultMessage, onClearFilters, selectedIds, onSelectionChange, bulkActions } = props;
  const { onRowClick, rowActions, activeRowId, sort, onSortChange } = props;
  const selectable = Boolean(selectedIds && onSelectionChange);
  const ids = rows?.map(getRowId) ?? [];
  const allSelected = selectable && ids.length > 0 && ids.every((id) => selectedIds!.has(id));

  // Tải lại lỗi mà còn dữ liệu cũ thì giữ bảng, lỗi đã báo bằng toast
  if (error && !rows?.length) {
    return <LoadError message={error.message} onRetry={error.onRetry} />;
  }
  // Rỗng / không có kết quả vẫn giữ khung và header bảng; thông báo nằm trong thân bảng
  const isEmpty = !loading && rows?.length === 0;
  const emptyState =
    activeFilters.length > 0 ? (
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

  const toggle = (id: string) => {
    const next = new Set(selectedIds);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    onSelectionChange!(next);
  };

  return (
    <div className={styles.wrap} data-refreshing={refreshing || undefined}>
      {refreshing && (
        <div className={styles.progress} role="status">
          <span className="sr-only">{DATA_TEXT.loading}</span>
        </div>
      )}
      <table
        className={styles.table}
        style={{ minWidth: columns.reduce((sum, c) => sum + (c.width ?? FLEX_COLUMN_MIN), 0) }}
        aria-label={label}
        aria-busy={loading || refreshing || undefined}
      >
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
              <HeaderCell key={c.key} column={c} sort={sort} onSortChange={onSortChange} />
            ))}
            {rowActions && (
              <th className={styles.actions}>
                <span className="sr-only">{DATA_TEXT.actions}</span>
              </th>
            )}
          </tr>
        </thead>
        <tbody>
          {isEmpty && (
            <tr className={styles.emptyRow}>
              <td colSpan={columns.length + (selectable ? 1 : 0) + (rowActions ? 1 : 0)}>
                {emptyState}
              </td>
            </tr>
          )}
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
                              // Có icon thì chỉ hiện icon để thanh nổi che ít dữ liệu nhất
                              iconOnly={Boolean(a.icon)}
                              aria-label={a.label}
                              title={a.label}
                              disabled={a.disabled}
                              className={a.tone === "danger" ? styles.dangerAction : undefined}
                              data-hover-tone={
                                a.tone === "danger" ? "danger" : a.icon && ACTION_HOVER_TONE[a.icon]
                              }
                              onClick={a.onSelect}
                            >
                              {a.icon ? null : a.label}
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
