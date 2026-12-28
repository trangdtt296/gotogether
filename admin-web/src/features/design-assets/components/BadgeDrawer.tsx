"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Controller, useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { FormRootError } from "@/components/form";
import { LoadError } from "@/components/data";
import { StampIconOptions } from "@/components/stamps";
import {
  Banner,
  Button,
  Drawer,
  Input,
  Select,
  Skeleton,
  Switch,
  Textarea,
  toast,
} from "@/components/ui";
import {
  BADGE_METRICS,
  badgesKey,
  NEW_BADGE_RULES,
  savedMessage,
  stampIconsKey,
  type Badge,
} from "@/features/design-assets/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { errorMessageOf } from "@/lib/http";
import { BadgePicture, BuiltInBadgeIcon } from "./BadgePicture";
import { DeleteAssetButton } from "./DeleteAssetButton";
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
  ruleType: z.string().min(1, "Chọn điều kiện."),
  stampIconId: z.number().nullable(),
});
type Values = z.infer<typeof schema>;
type NewRule = (typeof NEW_BADGE_RULES)[number];

/**
 * BR-04, BR-09: thêm huy hiệu ({@code badge} trống) hoặc sửa tên, mô tả, ngưỡng, hình, bật / tắt.
 * Loại điều kiện cố định từ lúc tạo; huy hiệu đã nhận không thu hồi.
 */
export function BadgeDrawer({ badge, onClose }: { badge: Badge | null; onClose: () => void }) {
  const client = useQueryClient();
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: {
      name: badge?.name ?? "",
      description: badge?.description ?? "",
      threshold: badge?.threshold ?? 1,
      enabled: badge?.enabled ?? false,
      ruleType: badge?.ruleType ?? "",
      stampIconId: badge?.stampIcon?.id ?? null,
    },
  });
  const { errors, isDirty } = form.formState;
  const [threshold, description, enabled, ruleType, iconId] = useWatch({
    control: form.control,
    name: ["threshold", "description", "enabled", "ruleType", "stampIconId"],
  });
  const icons = useQuery({
    queryKey: stampIconsKey,
    queryFn: () => unwrap(api.GET("/admin/stamp-icons")),
  });
  const picture =
    icons.data?.find((i) => i.id === iconId) ??
    (badge?.stampIcon?.id === iconId ? badge?.stampIcon : null);
  // Mô tả là chữ tự do nên dễ quên sửa số theo ngưỡng mới
  const staleDescription =
    (badge ? threshold !== badge.threshold : description.trim() !== "") &&
    !Number.isNaN(threshold) &&
    !new RegExp(`(^|\\D)${threshold}(\\D|$)`).test(description);
  const save = useMutation({
    mutationFn: ({ ruleType, stampIconId, enabled, ...common }: Values) =>
      badge
        ? unwrap(
            api.PUT("/admin/badges/{id}", {
              params: { path: { id: badge.id } },
              body: { ...common, enabled, stampIconId },
            }),
          )
        : unwrap(
            api.POST("/admin/badges", {
              body: { ...common, ruleType: ruleType as NewRule, stampIconId: stampIconId! },
            }),
          ),
    onSuccess: (saved) => {
      toast({ tone: "success", title: savedMessage(saved.name) });
      client.invalidateQueries({ queryKey: badgesKey });
      onClose();
    },
    onError: (error) =>
      applyApiErrorToForm(error, form.setError, {
        fields: ["name", "description", "threshold", "ruleType", "stampIconId"],
      }),
  });
  const { requestClose, dialog } = useConfirmClose(isDirty, onClose);
  const metric = BADGE_METRICS[ruleType] ?? ruleType;
  const thresholdEditable = badge?.thresholdEditable ?? true;
  const submit = form.handleSubmit((v) => {
    // Chỉ huy hiệu có sẵn mới có biểu tượng riêng để bỏ trống hình (BR-09)
    if (v.stampIconId === null && !badge?.builtIn) {
      form.setError("stampIconId", { type: "validate", message: "Chọn hình huy hiệu." });
      return;
    }
    save.mutate(v);
  });

  return (
    <Drawer
      open
      onOpenChange={(open) => !open && !save.isPending && requestClose()}
      title={badge ? `Sửa ${badge.name}` : "Thêm huy hiệu"}
      description={
        badge
          ? `${badge.awardedCount.toLocaleString("vi-VN")} người đã nhận`
          : "Huy hiệu mới ở trạng thái Tắt, xem lại rồi bật."
      }
      footer={
        <>
          {badge && !badge.builtIn && (
            <div className={styles.footerStart}>
              <DeleteAssetButton
                name={badge.name}
                size="md"
                usage={
                  badge.awardedCount > 0
                    ? `${badge.awardedCount.toLocaleString("vi-VN")} người đã nhận`
                    : undefined
                }
                request={() =>
                  unwrap(api.DELETE("/admin/badges/{id}", { params: { path: { id: badge.id } } }))
                }
                onDeleted={onClose}
              />
            </div>
          )}
          <Button variant="secondary" onClick={requestClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button type="submit" form="badge-form" loading={save.isPending}>
            Lưu
          </Button>
        </>
      }
    >
      <form id="badge-form" className={styles.stack} noValidate onSubmit={submit}>
        <FormRootError errors={errors} />
        {badge && (
          <div className={styles.statusRow}>
            <Controller
              control={form.control}
              name="enabled"
              render={({ field }) => (
                <Switch label="Đang bật" checked={field.value} onCheckedChange={field.onChange} />
              )}
            />
            <p className={styles.note}>
              {enabled
                ? "Người chơi đạt điều kiện thì nhận được huy hiệu này."
                : "Khi tắt, huy hiệu ẩn khỏi Bộ sưu tập của người chưa đạt và không trao thêm."}
            </p>
          </div>
        )}
        <Input
          label="Tên huy hiệu"
          required
          maxLength={NAME_MAX}
          autoComplete="off"
          error={errors.name?.message}
          {...form.register("name")}
        />
        {!badge && (
          <Controller
            control={form.control}
            name="ruleType"
            render={({ field }) => (
              <Select
                label="Điều kiện"
                required
                placeholder="Chọn điều kiện"
                error={errors.ruleType?.message}
                options={NEW_BADGE_RULES.map((r) => ({ value: r, label: BADGE_METRICS[r]! }))}
                ref={field.ref}
                value={field.value}
                onBlur={field.onBlur}
                onValueChange={field.onChange}
              />
            )}
          />
        )}
        <Input
          label={thresholdEditable && metric ? `Ngưỡng (${metric.toLowerCase()})` : "Ngưỡng"}
          type="number"
          inputMode="numeric"
          required
          min={1}
          max={999}
          hint={
            badge
              ? "Áp dụng từ lúc lưu. Người đã nhận vẫn giữ huy hiệu."
              : "Người chơi đạt từ con số này trở lên thì nhận huy hiệu."
          }
          lockedReason={thresholdEditable ? undefined : "Tính theo số tuần thật của từng mùa."}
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
            Mô tả chưa nhắc tới ngưỡng {badge ? "mới " : ""}({threshold}). Kiểm tra lại để người
            chơi không hiểu nhầm.
          </Banner>
        )}
        <div>
          <p className={styles.fieldLabel}>
            Hình huy hiệu
            {!badge?.builtIn && (
              <span className={styles.required} aria-hidden>
                {" "}
                *
              </span>
            )}
          </p>
          <div className={styles.badgeName}>
            <BadgePicture icon={picture} code={badge?.code} large />
            <p className={styles.note}>Xem trước như trên app. App tự tô màu theo bộ giao diện.</p>
          </div>
        </div>
        {icons.data ? (
          <Controller
            control={form.control}
            name="stampIconId"
            render={({ field }) => (
              <StampIconOptions
                icons={icons.data.filter((i) => i.enabled)}
                current={badge?.stampIcon}
                value={field.value}
                onChange={(id) => {
                  form.clearErrors("stampIconId");
                  field.onChange(id);
                }}
                label="Hình huy hiệu"
                fallback={
                  badge?.builtIn
                    ? {
                        label: "Mặc định",
                        picture: <BuiltInBadgeIcon code={badge.code} size={32} />,
                      }
                    : undefined
                }
              />
            )}
          />
        ) : icons.error ? (
          <LoadError message={errorMessageOf(icons.error)} onRetry={() => void icons.refetch()} />
        ) : (
          <Skeleton height={160} />
        )}
        {errors.stampIconId?.message && (
          <p className={styles.error} role="alert">
            {errors.stampIconId.message}
          </p>
        )}
      </form>
      {dialog}
    </Drawer>
  );
}
