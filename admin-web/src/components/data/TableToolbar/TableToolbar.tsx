"use client";

import { Popover } from "radix-ui";
import { DATA_TEXT } from "@/components/data/texts";
import { Button, Icon, Select } from "@/components/ui";
import styles from "./TableToolbar.module.css";

export interface ToolbarFilter {
  key: string;
  label: string;
  options: { value: string; label: string }[];
}

export interface TableToolbarProps {
  query: string;
  onQueryChange: (value: string) => void;
  searchPlaceholder: string;
  filters?: ToolbarFilter[];
  values?: Record<string, string>;
  onFilterChange?: (key: string, value: string) => void;
  onClear?: () => void;
  /** Nút bên phải, vd "Thêm thành phố". */
  actions?: React.ReactNode;
}

/** Hàng trên bảng: ô tìm kiếm bên trái; nút "Lọc" và nút chính bên phải. */
export function TableToolbar(props: TableToolbarProps) {
  const { query, onQueryChange, searchPlaceholder, filters = [], values = {} } = props;
  const count = filters.filter((f) => values[f.key]).length;
  return (
    <div className={styles.toolbar} role="search" aria-label={DATA_TEXT.filters}>
      <label className={styles.search}>
        <Icon name="search" size={16} />
        <input
          type="search"
          placeholder={searchPlaceholder}
          aria-label={searchPlaceholder}
          value={query}
          onChange={(e) => onQueryChange(e.target.value)}
        />
      </label>
      <div className={styles.right}>
        {filters.length > 0 && (
          <Popover.Root>
            <Popover.Trigger className={styles.filterButton}>
              {DATA_TEXT.filter}
              {count > 0 && <span className={styles.count}>{count}</span>}
              <Icon name="filter" size={16} />
            </Popover.Trigger>
            <Popover.Portal>
              <Popover.Content
                className={styles.panel}
                align="end"
                sideOffset={6}
                // Mở bộ lọc chưa chọn ô nào: focus vào khung, không vào ô đầu tiên
                onOpenAutoFocus={(e) => {
                  e.preventDefault();
                  (e.currentTarget as HTMLElement).focus();
                }}
              >
                {filters.map((f) => (
                  <Select
                    key={f.key}
                    id={`filter-${f.key}`}
                    label={f.label}
                    placeholder={DATA_TEXT.all}
                    options={f.options}
                    clearable
                    value={values[f.key] ?? ""}
                    onValueChange={(v) => props.onFilterChange?.(f.key, v)}
                  />
                ))}
                <Button variant="ghost" size="sm" disabled={count === 0} onClick={props.onClear}>
                  {DATA_TEXT.clearFilters}
                </Button>
              </Popover.Content>
            </Popover.Portal>
          </Popover.Root>
        )}
        {props.actions}
      </div>
    </div>
  );
}
