"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { LoadError } from "@/components/data";
import { StampPreview } from "@/components/stamps";
import { Badge, Button, Skeleton, Switch, toast } from "@/components/ui";
import { iconUsage, stampIconsKey, type StampIcon } from "@/features/design-assets/types";
import { missionQueryKeys } from "@/features/missions/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { DeleteAssetButton } from "./DeleteAssetButton";
import { StampIconDialog } from "./StampIconDialog";
import styles from "./assets.module.css";

/** Luồng chính 2: danh sách hình tem, xem trước trên 3 loại dấu, thêm, bật / tắt (BR-06, BR-07). */
export function StampTab() {
  const client = useQueryClient();
  const [editing, setEditing] = useState<StampIcon | "new" | null>(null);
  const icons = useQuery({
    queryKey: stampIconsKey,
    queryFn: () => unwrap(api.GET("/admin/stamp-icons")),
  });
  const toggle = useMutation({
    mutationFn: ({ id, enabled }: { id: number; enabled: boolean }) =>
      unwrap(
        api.PUT("/admin/stamp-icons/{id}/enabled", { params: { path: { id } }, body: { enabled } }),
      ),
    onError: (error) => {
      if (isBusinessError(error)) toast({ tone: "danger", title: errorMessageOf(error) });
    },
    onSettled: () => {
      void client.invalidateQueries({ queryKey: stampIconsKey });
      // Danh sách chọn ở form nhiệm vụ (ADM-04)
      void client.invalidateQueries({ queryKey: missionQueryKeys.options });
    },
  });

  return (
    <div className={styles.stack}>
      <div className={styles.toolbar}>
        <p className={styles.note}>
          Hình đang bật chọn được khi tạo nhiệm vụ và huy hiệu. Tắt hình thì nơi đang dùng vẫn giữ
          nguyên.
        </p>
        <Button icon="plus" onClick={() => setEditing("new")}>
          Thêm hình
        </Button>
      </div>
      {icons.error ? (
        <LoadError message={errorMessageOf(icons.error)} onRetry={() => void icons.refetch()} />
      ) : !icons.data ? (
        <Skeleton height={320} />
      ) : (
        <ul className={styles.grid} aria-label="Danh sách hình tem">
          {icons.data.map((icon) => (
            <li key={icon.id} className={styles.template} aria-label={icon.name}>
              <div className={styles.stamps}>
                <StampPreview icon={icon} difficulty="EASY" />
                <StampPreview icon={icon} difficulty="MEDIUM" />
                <StampPreview icon={icon} difficulty="HARD" />
              </div>
              <div className={styles.templateHead}>
                <strong>{icon.name}</strong>
                <Badge tone={icon.enabled ? "success" : "neutral"}>
                  {icon.enabled ? "Bật" : "Tắt"}
                </Badge>
              </div>
              <p className={styles.note}>
                {icon.builtIn ? "Hình có sẵn" : "Hình tải lên"} ·{" "}
                {iconUsage(icon) ?? "Chưa nơi nào dùng"}
              </p>
              <div className={styles.templateActions}>
                <Switch
                  label="Cho chọn khi tạo nhiệm vụ"
                  checked={icon.enabled}
                  disabled={toggle.isPending}
                  onCheckedChange={(enabled) => toggle.mutate({ id: icon.id, enabled })}
                />
                {!icon.builtIn && (
                  <div className={styles.buttons}>
                    <Button variant="secondary" size="sm" onClick={() => setEditing(icon)}>
                      Sửa
                    </Button>
                    <DeleteAssetButton
                      name={icon.name}
                      usage={iconUsage(icon)}
                      request={() =>
                        unwrap(
                          api.DELETE("/admin/stamp-icons/{id}", {
                            params: { path: { id: icon.id } },
                          }),
                        )
                      }
                    />
                  </div>
                )}
              </div>
            </li>
          ))}
        </ul>
      )}
      {editing && (
        <StampIconDialog
          icon={editing === "new" ? null : editing}
          onClose={() => setEditing(null)}
        />
      )}
    </div>
  );
}
