"use client";

import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { DataTable, type Column } from "@/components/data";
import { Badge } from "@/components/ui";
import { BADGE_METRICS, badgesKey, type Badge as Row } from "@/features/design-assets/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { BadgeDrawer } from "./BadgeDrawer";
import styles from "./assets.module.css";

const COLUMNS: Column<Row>[] = [
  {
    key: "name",
    header: "Huy hiệu",
    cell: (b) => (
      <>
        <strong>{b.name}</strong>
        <span className={styles.sub}>{b.description}</span>
      </>
    ),
  },
  {
    key: "rule",
    header: "Điều kiện",
    cell: (b) => {
      const metric = BADGE_METRICS[b.ruleType] ?? b.ruleType;
      return b.thresholdEditable ? `${metric}: từ ${b.threshold}` : metric;
    },
  },
  {
    key: "awarded",
    header: "Đã nhận",
    numeric: true,
    width: 120,
    cell: (b) => b.awardedCount.toLocaleString("vi-VN"),
  },
  {
    key: "enabled",
    header: "Trạng thái",
    width: 130,
    cell: (b) => (
      <Badge tone={b.enabled ? "success" : "neutral"}>{b.enabled ? "Bật" : "Tắt"}</Badge>
    ),
  },
];

/** Luồng chính 3: huy hiệu của APP-26, bấm một dòng để sửa. */
export function BadgeTab() {
  const [editing, setEditing] = useState<Row | null>(null);
  const badges = useQuery({
    queryKey: badgesKey,
    queryFn: () => unwrap(api.GET("/admin/badges")),
  });
  return (
    <div className={styles.stack}>
      <p className={styles.note}>Bấm một huy hiệu để sửa. Biểu tượng có sẵn trong app.</p>
      <DataTable
        label="Danh sách huy hiệu"
        columns={COLUMNS}
        rows={badges.data}
        getRowId={(b) => String(b.id)}
        loading={badges.isLoading}
        error={
          badges.error
            ? { message: errorMessageOf(badges.error), onRetry: () => badges.refetch() }
            : undefined
        }
        empty={{ title: "Chưa có huy hiệu", description: "Huy hiệu được tạo sẵn cùng hệ thống." }}
        onRowClick={setEditing}
      />
      {editing && <BadgeDrawer badge={editing} onClose={() => setEditing(null)} />}
    </div>
  );
}
