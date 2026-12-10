"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { Banner, Button, ConfirmDialog, Drawer, Input, toast } from "@/components/ui";
import { formatDate, seasonEndDate } from "@/features/seasons/dates";
import { SEASON_MSG, seasonToast } from "@/features/seasons/messages";
import { SEASON_NAME_MAX, type Season, type SeasonDefaults } from "@/features/seasons/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import styles from "./seasons.module.css";

const schema = ({ minWeeks, maxWeeks }: SeasonDefaults) =>
  z.object({
    name: z.string().trim().min(1, "Nhập tên mùa.").max(SEASON_NAME_MAX),
    // V-01: chồng lấn, khoảng cách giữa các mùa do máy chủ kiểm tra
    startDate: z.string().min(1, "Chọn ngày bắt đầu."),
    weeks: z
      .number({ error: `Nhập số tuần từ ${minWeeks} đến ${maxWeeks}.` })
      .int("Số tuần là số nguyên.")
      .min(minWeeks, `Mùa tối thiểu ${minWeeks} tuần.`)
      .max(maxWeeks, `Mùa tối đa ${maxWeeks} tuần.`),
  });
type Values = z.infer<ReturnType<typeof schema>>;

export type SeasonFormMode =
  { kind: "create"; startDate: string } | { kind: "edit"; season: Season };

/** Biểu mẫu tạo mùa (AC-01); sửa mùa Sắp tới, rút ngắn mùa Đang chạy (AC-04). */
export function SeasonFormDrawer({
  mode,
  defaults,
  onClose,
  onSaved,
}: {
  mode: SeasonFormMode;
  defaults: SeasonDefaults;
  onClose: () => void;
  onSaved: () => void;
}) {
  const editing = mode.kind === "edit" ? mode.season : null;
  const running = editing?.status === "RUNNING";
  const startLocked = editing != null && !editing.startDateEditable;
  const weeksLocked = startLocked && !running;
  // Mùa đang chạy chỉ rút ngắn (AC-04)
  const limits = running
    ? { ...defaults, minWeeks: editing.shortestWeeks, maxWeeks: editing.weeks }
    : defaults;
  /** Giá trị chờ xác nhận khi kết thúc sớm mùa đang chạy. */
  const [pending, setPending] = useState<Values | null>(null);
  const form = useForm<Values>({
    resolver: zodResolver(schema(limits)),
    defaultValues: {
      name: editing?.name ?? "",
      startDate: mode.kind === "edit" ? mode.season.startDate : mode.startDate,
      weeks: editing?.weeks ?? defaults.defaultWeeks,
    },
  });
  const startDate = useWatch({ control: form.control, name: "startDate" });

  const save = useMutation({
    mutationFn: (body: Values) =>
      editing
        ? unwrap(api.PUT("/admin/seasons/{id}", { params: { path: { id: editing.id } }, body }))
        : unwrap(api.POST("/admin/seasons", { body })),
    onSuccess: (season) => {
      toast({ tone: "success", title: seasonToast("saved", season.name) });
      onSaved();
    },
    onError: (error) => {
      setPending(null);
      applyApiErrorToForm(error, form.setError, {
        fields: ["name", "startDate", "weeks"],
        codeToField: { [SEASON_MSG.invalidStartDate]: "startDate" },
      });
    },
  });
  const submit = (v: Values) => {
    if (running && v.weeks < editing.weeks) setPending(v);
    else save.mutate(v);
  };
  const weeks = useWatch({ control: form.control, name: "weeks" });
  const { requestClose, dialog: leaveDialog } = useConfirmClose(form.formState.isDirty, onClose);
  const errors = form.formState.errors;
  const formId = "season-form";

  return (
    <Drawer
      open
      onOpenChange={(open) => !open && !save.isPending && requestClose()}
      title={editing ? `Sửa ${editing.name}` : "Tạo mùa"}
      footer={
        <>
          <Button variant="secondary" onClick={requestClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button type="submit" form={formId} loading={save.isPending}>
            {editing ? "Lưu" : "Tạo mùa"}
          </Button>
        </>
      }
    >
      <form id={formId} className={styles.form} noValidate onSubmit={form.handleSubmit(submit)}>
        <FormRootError errors={errors} />
        <p className={styles.summary}>Áp dụng cho tất cả thành phố.</p>
        <Input
          label="Tên mùa"
          required
          autoFocus
          maxLength={SEASON_NAME_MAX}
          hint={`Tối đa ${SEASON_NAME_MAX} ký tự.`}
          error={errors.name?.message}
          {...form.register("name")}
        />
        <Input
          label="Ngày bắt đầu"
          type="date"
          required
          hint="Không trùng mùa khác. Mỗi tuần tính 7 ngày từ ngày này."
          readOnly={startLocked}
          lockedReason={
            running ? "Mùa đang chạy." : startLocked ? "Mùa đã xếp lịch nhiệm vụ." : undefined
          }
          error={errors.startDate?.message}
          {...form.register("startDate")}
        />
        <Input
          label="Số tuần"
          type="number"
          inputMode="numeric"
          required
          min={limits.minWeeks}
          max={limits.maxWeeks}
          hint={
            running
              ? `Chỉ rút ngắn được: ${limits.minWeeks}–${limits.maxWeeks} tuần.`
              : `${limits.minWeeks}–${limits.maxWeeks} tuần.`
          }
          readOnly={weeksLocked}
          lockedReason={weeksLocked ? "Mùa đã xếp lịch nhiệm vụ." : undefined}
          error={errors.weeks?.message}
          {...form.register("weeks", { valueAsNumber: true })}
        />
        {startDate && weeks >= limits.minWeeks && weeks <= limits.maxWeeks && (
          <p className={styles.summary} aria-live="polite">
            Kết thúc ngày {formatDate(seasonEndDate(startDate, weeks))} ({weeks} tuần, {weeks * 7}{" "}
            ngày).
          </p>
        )}
        {running && (
          <Banner tone="warning">
            Rút ngắn xong không kéo dài lại được. Mùa sau (nếu có) giữ nguyên ngày.
          </Banner>
        )}
      </form>
      {pending && editing && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !save.isPending && setPending(null)}
          title={`Kết thúc sớm ${editing.name}?`}
          description={`Mùa sẽ kết thúc ngày ${formatDate(seasonEndDate(editing.startDate, pending.weeks))} thay vì ${formatDate(editing.endDate)}. Lịch nhiệm vụ của các tuần bị bỏ sẽ bị xóa. Không kéo dài lại được.`}
          confirmLabel="Kết thúc sớm"
          loading={save.isPending}
          onConfirm={() => save.mutate(pending)}
        />
      )}
      {leaveDialog}
    </Drawer>
  );
}
