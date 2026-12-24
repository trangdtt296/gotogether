"use client";

import { useId, useState } from "react";
import grid from "@/components/data/FilterGrid/FilterGrid.module.css";
import { DATA_TEXT } from "@/components/data/texts";
import { Button, DateRangePicker, fieldStyles, Select } from "@/components/ui";
import styles from "./FilterPanel.module.css";

export interface FilterField {
  key: string;
  label: string;
  /** `dateRange`: một ô chọn khoảng ngày, `key` giữ ngày đầu, `toKey` giữ ngày cuối. */
  type?: "select" | "dateRange";
  toKey?: string;
  /** Ngày cuối được chọn của `dateRange`. */
  max?: string;
  options?: { value: string; label: string }[];
  /** Giá trị khi chưa lọc; có giá trị này thì ô không bỏ chọn được. */
  defaultValue?: string;
  /** Ẩn / hiện theo các ô đang chọn. */
  visibleWhen?: (draft: Record<string, string>) => boolean;
}

export interface FilterPanelProps {
  /** Ô tìm, đứng đầu, dài gấp đôi ô lọc. `short`: bằng ô lọc, khi chỉ tìm tên ngắn. */
  search: { key: string; label: string; placeholder: string; short?: boolean };
  fields: FilterField[];
  /** Bộ lọc đang áp dụng. */
  values: Record<string, string>;
  /** Bấm "Tìm kiếm" / Enter (nhận mọi ô) hoặc "Xóa lọc" (nhận rỗng). */
  onApply: (values: Record<string, string>) => void;
}

/**
 * Khung tìm và lọc phía trên bảng, dùng chung cho mọi màn danh sách (docs/conventions/web.md). Mọi
 * ô luôn hiện: ô tìm 2 cột, ô lọc 1 cột, hết chỗ thì xuống hàng; nút "Tìm kiếm" luôn sát phải.
 */
export function FilterPanel({ search, fields, values, onApply }: FilterPanelProps) {
  const id = useId();
  const applied = JSON.stringify(values);
  const [state, setState] = useState({ applied, draft: values });
  // Bộ lọc đổi từ ngoài (URL, "Xóa lọc" ở bảng trống) thì các ô nhận giá trị mới
  if (state.applied !== applied) setState({ applied, draft: values });
  const draft = state.draft;
  const merge = (next: Record<string, string>) =>
    setState({ applied, draft: { ...draft, ...next } });
  const set = (key: string, value: string) => merge({ [key]: value });

  const visible = fields.filter((f) => f.visibleWhen?.(draft) ?? true);

  const control = (f: FilterField) =>
    f.type === "dateRange" && f.toKey ? (
      <div key={f.key} className={`${grid.item} ${styles.field}`}>
        <span className={grid.label}>{f.label}</span>
        <DateRangePicker
          label={f.label}
          max={f.max}
          value={{ from: draft[f.key] ?? "", to: draft[f.toKey] ?? "" }}
          onChange={({ from, to }) => merge({ [f.key]: from, [f.toKey!]: to })}
        />
      </div>
    ) : (
      <div key={f.key} className={`${grid.item} ${styles.field}`}>
        <Select
          id={`${id}-${f.key}`}
          label={f.label}
          placeholder={DATA_TEXT.all}
          options={f.options ?? []}
          clearable={!f.defaultValue}
          value={draft[f.key] || f.defaultValue || ""}
          onValueChange={(v) => set(f.key, v)}
        />
      </div>
    );

  const items = [
    <div
      key="search"
      className={`${grid.item} ${styles.field} ${search.short ? "" : `${grid.wide} ${styles.search}`}`}
    >
      <label htmlFor={`${id}-search`} className={grid.label}>
        {search.label}
      </label>
      <input
        id={`${id}-search`}
        type="search"
        className={fieldStyles.control}
        placeholder={search.placeholder}
        autoComplete="off"
        value={draft[search.key] ?? ""}
        onChange={(e) => set(search.key, e.target.value)}
      />
    </div>,
    ...visible.map(control),
  ];

  return (
    <form
      className={`${grid.grid} ${styles.panel}`}
      data-few={visible.length <= 3}
      role="search"
      aria-label={DATA_TEXT.filters}
      onSubmit={(e) => {
        e.preventDefault();
        onApply(draft);
      }}
    >
      {items.slice(0, -1)}
      <div className={styles.last}>
        {items.at(-1)}
        <div className={styles.buttons}>
          {Object.values(values).some(Boolean) && (
            <Button
              variant="ghost"
              onClick={() => {
                setState({ applied, draft: {} });
                onApply({});
              }}
            >
              {DATA_TEXT.clearFilters}
            </Button>
          )}
          <Button type="submit" icon="search">
            {DATA_TEXT.search}
          </Button>
        </div>
      </div>
    </form>
  );
}
