"use client";

import { useId, useState } from "react";
import { DATA_TEXT } from "@/components/data/texts";
import { Button, fieldStyles, Select } from "@/components/ui";
import styles from "./FilterPanel.module.css";

export interface FilterField {
  key: string;
  label: string;
  type?: "select" | "date";
  options?: { value: string; label: string }[];
  /** Giá trị khi chưa lọc; có giá trị này thì ô không bỏ chọn được. */
  defaultValue?: string;
  /** Ẩn / hiện theo các ô đang chọn. */
  visibleWhen?: (draft: Record<string, string>) => boolean;
}

export interface FilterPanelProps {
  /** Ô tìm, đứng đầu. */
  search: { key: string; label: string; placeholder: string };
  fields: FilterField[];
  /** Bộ lọc đang áp dụng. */
  values: Record<string, string>;
  /** Bấm "Tìm kiếm" / Enter (nhận mọi ô) hoặc "Xóa lọc" (nhận rỗng). */
  onApply: (values: Record<string, string>) => void;
}

/**
 * Khung tìm và lọc phía trên bảng, dùng chung cho mọi màn danh sách (docs/conventions/web.md). Mọi
 * bộ lọc luôn hiện, tự xuống hàng khi hẹp; nút "Tìm kiếm" luôn ở góc phải dưới.
 */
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
      <div className={styles.fields}>
        <div className={[styles.field, styles.search].join(" ")}>
          <label htmlFor={`${id}-search`} className={styles.label}>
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
        </div>
        {visible.map(control)}
      </div>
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
    </form>
  );
}
