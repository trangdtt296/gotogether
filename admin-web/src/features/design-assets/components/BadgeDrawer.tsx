"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Controller, useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { FormRootError } from "@/components/form";
import { Banner, Button, Checkbox, Drawer, Input, Textarea, toast } from "@/components/ui";
import { BADGE_METRICS, badgesKey, savedMessage, type Badge } from "@/features/design-assets/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import styles from "./assets.module.css";

const NAME_MAX = 60;
const DESCRIPTION_MAX = 200;
const THRESHOLD_ERROR = "Ngưỡng từ 1 đến 999.";

const schema = z.object({
  name: z.string().trim().min(1, "Nhập tên huy hiệu.").max(NAME_MAX),
  description: z.string().trim().min(1, "Nhập mô tả cách đạt.").max(DESCRIPTION_MAX),
  threshold: z
    .number({ error: THRESHOLD_ERROR })
    .int(THRESHOLD_ERROR)
    .min(1, THRESHOLD_ERROR)
    .max(999, THRESHOLD_ERROR),
  enabled: z.boolean(),
});
type Values = z.infer<typeof schema>;

/** BR-04: sửa tên, mô tả, ngưỡng, bật / tắt; không thu hồi huy hiệu đã nhận. */
export function BadgeDrawer({ badge, onClose }: { badge: Badge; onClose: () => void }) {
  const client = useQueryClient();
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: {
      name: badge.name,
      description: badge.description,
      threshold: badge.threshold,
      enabled: badge.enabled,
    },
  });
  const { errors, isDirty } = form.formState;
  const [threshold, description, enabled] = useWatch({
    control: form.control,
    name: ["threshold", "description", "enabled"],
  });
  // Mô tả là chữ tự do nên dễ quên sửa số theo ngưỡng mới
  const staleDescription =
    threshold !== badge.threshold &&
    !Number.isNaN(threshold) &&
    !new RegExp(`(^|\\D)${threshold}(\\D|$)`).test(description);
  const save = useMutation({
    mutationFn: (body: Values) =>
      unwrap(api.PUT("/admin/badges/{id}", { params: { path: { id: badge.id } }, body })),
    onSuccess: (saved) => {
      toast({ tone: "success", title: savedMessage(saved.name) });
      client.invalidateQueries({ queryKey: badgesKey });
      onClose();
    },
    onError: (error) =>
      applyApiErrorToForm(error, form.setError, { fields: ["name", "description", "threshold"] }),
  });
  const { requestClose, dialog } = useConfirmClose(isDirty, onClose);
  const metric = BADGE_METRICS[badge.ruleType] ?? badge.ruleType;

  return (
    <Drawer
      open
      onOpenChange={(open) => !open && !save.isPending && requestClose()}
      title={`Sửa ${badge.name}`}
      description={`${badge.awardedCount.toLocaleString("vi-VN")} người đã nhận`}
      footer={
        <>
          <Button variant="secondary" onClick={requestClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button type="submit" form="badge-form" loading={save.isPending}>
            Lưu
          </Button>
        </>
      }
    >
      <form
        id="badge-form"
        className={styles.stack}
        noValidate
        onSubmit={form.handleSubmit((v) => save.mutate(v))}
      >
        <FormRootError errors={errors} />
        <Input
          label="Tên huy hiệu"
          required
          maxLength={NAME_MAX}
          autoComplete="off"
          error={errors.name?.message}
          {...form.register("name")}
        />
        <Input
          label={badge.thresholdEditable ? `Ngưỡng (${metric.toLowerCase()})` : "Ngưỡng"}
          type="number"
          inputMode="numeric"
          required
          min={1}
          max={999}
          hint="Áp dụng từ lúc lưu. Người đã nhận vẫn giữ huy hiệu."
          lockedReason={
            badge.thresholdEditable ? undefined : "Tính theo số tuần thật của từng mùa."
          }
          error={errors.threshold?.message}
          {...form.register("threshold", { valueAsNumber: true })}
        />
        <Textarea
          label="Mô tả cách đạt"
          required
          rows={3}
          maxLength={DESCRIPTION_MAX}
          error={errors.description?.message}
          {...form.register("description")}
        />
        {staleDescription && (
          <Banner tone="warning">
            Mô tả chưa nhắc tới ngưỡng mới ({threshold}). Kiểm tra lại để người chơi không hiểu
            nhầm.
          </Banner>
        )}
        <Controller
          control={form.control}
          name="enabled"
          render={({ field }) => (
            <Checkbox label="Đang bật" checked={field.value} onCheckedChange={field.onChange} />
          )}
        />
        {!enabled && (
          <p className={styles.note}>
            Khi tắt, huy hiệu ẩn khỏi Bộ sưu tập của người chưa đạt và không trao thêm.
          </p>
        )}
      </form>
      {dialog}
    </Drawer>
  );
}
