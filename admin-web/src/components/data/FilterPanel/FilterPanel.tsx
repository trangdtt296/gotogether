"use client";

import { useId, useState } from "react";
import { DATA_TEXT } from "@/components/data/texts";
import { Button, fieldStyles, Icon, Select } from "@/components/ui";
import styles from "./FilterPanel.module.css";

export interface FilterField {
  key: string;
  label: string;
  type?: "select" | "date";
  options?: { value: string; label: string }[];
  /** Giá trị khi chưa lọc; có giá trị này thì ô không bỏ chọn được. */
  defaultValue?: string;
  /** Ẩn / hiện theo các ô đang chọn. Ô đang hiện nhờ điều kiện này sẽ tự mở phần lọc thêm. */
  visibleWhen?: (draft: Record<string, string>) => boolean;
}

export interface FilterPanelProps {
  /** Ô tìm bên trái. */
  search: { key: string; label: string; placeholder: string };
  fields: FilterField[];
  /** Bộ lọc đang áp dụng. */
  values: Record<string, string>;
  /** Bấm "Tìm kiếm" / Enter (nhận mọi ô) hoặc "Xóa lọc" (nhận rỗng). */
  onApply: (values: Record<string, string>) => void;
}

/** Số bộ lọc nằm cùng hàng với ô tìm; còn lại nằm trong phần mở rộng. */
const PRIMARY_COUNT = 2;

/** Khung lọc phía trên bảng (khuôn màn danh sách, xem docs/conventions/web.md). */
export function FilterPanel({ search, fields, values, onApply }: FilterPanelProps) {
  const id = useId();
  const applied = JSON.stringify(values);
  const [state, setState] = useState({ applied, draft: values });
  // Bộ lọc đổi từ ngoài (URL, "Xóa lọc" ở bảng trống) thì các ô nhận giá trị mới
  if (state.applied !== applied) setState({ applied, draft: values });
  const draft = state.draft;
  const set = (key: string, value: string) =>
    setState({ applied, draft: { ...draft, [key]: value } });

  const visible = fields.filter((f) => f.visibleWhen?.(draft) ?? true);
  const primary = visible.slice(0, PRIMARY_COUNT);
  const more = visible.slice(PRIMARY_COUNT);
  const [expanded, setExpanded] = useState(() => more.some((f) => values[f.key]));
  const open = expanded || more.some((f) => f.visibleWhen);

  // Tổng số điều kiện đang áp dụng (ô tìm + mọi bộ lọc, trừ ô đang ở giá trị mặc định), để thấy
  // cả khi phần mở rộng đang thu gọn
  const activeCount =
    (values[search.key] ? 1 : 0) +
    fields.filter((f) => values[f.key] && values[f.key] !== f.defaultValue).length;

  const control = (f: FilterField) =>
    f.type === "date" ? (
      <div key={f.key} className={styles.field}>
        <label htmlFor={`${id}-${f.key}`} className={styles.label}>
          {f.label}
        </label>
        <input
          id={`${id}-${f.key}`}
          type="date"
          className={fieldStyles.control}
          value={draft[f.key] ?? ""}
          onChange={(e) => set(f.key, e.target.value)}
        />
      </div>
    ) : (
      <div key={f.key} className={styles.field}>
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

  return (
    <form
      className={styles.panel}
      role="search"
      aria-label={DATA_TEXT.filters}
      onSubmit={(e) => {
        e.preventDefault();
        onApply(draft);
      }}
    >
      <div className={[styles.field, styles.search].join(" ")}>
        <label htmlFor={`${id}-search`} className={styles.label}>
          {search.label}
        </label>
        <div className={styles.searchBox}>
          <input
            id={`${id}-search`}
            type="search"
            placeholder={search.placeholder}
            value={draft[search.key] ?? ""}
            onChange={(e) => set(search.key, e.target.value)}
          />
        </div>
      </div>
      {primary.map(control)}
      <div className={styles.buttons}>
        {more.length > 0 && (
          <button
            type="button"
            className={styles.toggle}
            aria-expanded={open}
            aria-label={open ? DATA_TEXT.fewerFilters : DATA_TEXT.moreFilters}
            title={open ? DATA_TEXT.fewerFilters : DATA_TEXT.moreFilters}
            onClick={() => setExpanded(!open)}
          >
            <Icon name="filter" size={20} />
            {activeCount > 0 && <span className={styles.badge}>{activeCount}</span>}
          </button>
        )}
        <button
          type="submit"
          className={styles.submit}
          aria-label={DATA_TEXT.search}
          title={DATA_TEXT.search}
        >
          <Icon name="search" size={20} />
        </button>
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
      </div>
      {open && more.length > 0 && <div className={styles.more}>{more.map(control)}</div>}
    </form>
  );
}
