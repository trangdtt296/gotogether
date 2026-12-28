"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { LoadError } from "@/components/data";
import { Badge, Button, Skeleton, Switch, toast } from "@/components/ui";
import { templatesKey, type PosterTemplate } from "@/features/design-assets/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { DeleteAssetButton } from "./DeleteAssetButton";
import { PosterPreview } from "./PosterPreview";
import { TemplateDialog } from "./TemplateDialog";
import styles from "./assets.module.css";

/** Luồng chính 1, 4: các mẫu poster, tải lên, xem trước, bật / tắt. */
export function PosterTab() {
  const client = useQueryClient();
  const [editing, setEditing] = useState<PosterTemplate | "new" | null>(null);
  const templates = useQuery({
    queryKey: templatesKey,
    queryFn: () => unwrap(api.GET("/admin/poster-templates")),
  });
  // BR-01, AT-01: máy chủ chặn tắt mẫu cuối cùng (MSG-A20-02)
  const toggle = useMutation({
    mutationFn: ({ id, enabled }: { id: number; enabled: boolean }) =>
      unwrap(
        api.PUT("/admin/poster-templates/{id}/enabled", {
          params: { path: { id } },
          body: { enabled },
        }),
      ),
    onError: (error) => {
      if (isBusinessError(error)) toast({ tone: "danger", title: errorMessageOf(error) });
    },
    onSettled: () => client.invalidateQueries({ queryKey: templatesKey }),
  });

  return (
    <div className={styles.stack}>
      <div className={styles.toolbar}>
        <p className={styles.note}>
          Mẫu đang bật hiện ở Poster cuối mùa trên app. Khổ 9:16 dùng 4 ảnh, khổ 1:1 dùng 3 ảnh.
        </p>
        <Button icon="plus" onClick={() => setEditing("new")}>
          Thêm mẫu
        </Button>
      </div>
      {templates.error ? (
        <LoadError
          message={errorMessageOf(templates.error)}
          onRetry={() => void templates.refetch()}
        />
      ) : !templates.data ? (
        <Skeleton height={320} />
      ) : (
        <ul className={styles.grid} aria-label="Danh sách mẫu poster">
          {templates.data.map((t) => (
            <li key={t.id} className={styles.template} aria-label={t.name}>
              <div className={styles.previews}>
                <PosterPreview
                  frame="portrait"
                  textTone={t.textTone}
                  backgroundUrl={t.backgroundPortraitUrl}
                  label={`${t.name}, khổ 9:16`}
                />
                <PosterPreview
                  frame="square"
                  textTone={t.textTone}
                  backgroundUrl={t.backgroundSquareUrl}
                  label={`${t.name}, khổ 1:1`}
                />
              </div>
              <div className={styles.templateHead}>
                <strong>{t.name}</strong>
                <Badge tone={t.enabled ? "success" : "neutral"}>{t.enabled ? "Bật" : "Tắt"}</Badge>
              </div>
              <p className={styles.note}>
                {t.builtIn
                  ? "Mẫu có sẵn, trên app đổi màu theo bộ giao diện người chơi chọn."
                  : `Ảnh nền riêng, chữ ${t.textTone === "LIGHT" ? "sáng" : "tối"}.`}
              </p>
              <div className={styles.templateActions}>
                <Switch
                  label="Dùng trên app"
                  checked={t.enabled}
                  disabled={toggle.isPending}
                  onCheckedChange={(enabled) => toggle.mutate({ id: t.id, enabled })}
                />
                {!t.builtIn && (
                  <div className={styles.buttons}>
                    <Button variant="secondary" size="sm" onClick={() => setEditing(t)}>
                      Sửa
                    </Button>
                    <DeleteAssetButton
                      name={t.name}
                      request={() =>
                        unwrap(
                          api.DELETE("/admin/poster-templates/{id}", {
                            params: { path: { id: t.id } },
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
        <TemplateDialog
          template={editing === "new" ? null : editing}
          onClose={() => setEditing(null)}
        />
      )}
    </div>
  );
}
