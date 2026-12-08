"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { Button, Drawer, Input, toast } from "@/components/ui";
import { formatDate, isMonday, seasonEndDate } from "@/features/seasons/dates";
import { invalidStartDateText, SEASON_MSG } from "@/features/seasons/messages";
import { SEASON_NAME_MAX, type Season, type SeasonDefaults } from "@/features/seasons/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import styles from "./seasons.module.css";

const schema = ({ minWeeks, maxWeeks }: SeasonDefaults) =>
  z.object({
    name: z.string().trim().min(1, "Nhập tên mùa.").max(SEASON_NAME_MAX),
    // V-01: Thứ Hai (chồng lấn, khoảng cách do máy chủ kiểm tra)
    startDate: z.string().refine((v) => v !== "" && isMonday(v), invalidStartDateText()),
    weeks: z
      .number({ error: `Nhập số tuần từ ${minWeeks} đến ${maxWeeks}.` })
      .int("Số tuần là số nguyên.")
      .min(minWeeks, `Mùa tối thiểu ${minWeeks} tuần.`)
      .max(maxWeeks, `Mùa tối đa ${maxWeeks} tuần.`),
  });
type Values = z.infer<ReturnType<typeof schema>>;

export type SeasonFormMode =
  { kind: "create"; startDate: string } | { kind: "edit"; season: Season };

/** Biểu mẫu tạo mùa (AC-01); sửa chỉ áp dụng cho mùa Sắp tới. */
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
  const dateLocked = editing != null && !editing.startDateEditable;
  const form = useForm<Values>({
    resolver: zodResolver(schema(defaults)),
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
      toast({ tone: "success", title: `Đã lưu ${season.name}.` });
      onSaved();
    },
    onError: (error) =>
      applyApiErrorToForm(error, form.setError, {
        fields: ["name", "startDate", "weeks"],
        codeToField: { [SEASON_MSG.invalidStartDate]: "startDate" },
      }),
  });
  const weeks = useWatch({ control: form.control, name: "weeks" });
  const errors = form.formState.errors;
  const formId = "season-form";

  return (
    <Drawer
      open
      onOpenChange={(open) => !open && !save.isPending && onClose()}
      title={editing ? `Sửa ${editing.name}` : "Tạo mùa"}
      footer={
        <>
          <Button variant="secondary" onClick={onClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button type="submit" form={formId} loading={save.isPending}>
            {editing ? "Lưu" : "Tạo mùa"}
          </Button>
        </>
      }
    >
      <form
        id={formId}
        className={styles.form}
        noValidate
        onSubmit={form.handleSubmit((v) => save.mutate(v))}
      >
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
          hint="Thứ Hai, cách mùa liền kề đúng 1 tuần."
          readOnly={dateLocked}
          lockedReason={dateLocked ? "Mùa đã xếp lịch nhiệm vụ." : undefined}
          error={errors.startDate?.message}
          {...form.register("startDate")}
        />
        <Input
          label="Số tuần"
          type="number"
          inputMode="numeric"
          required
          min={defaults.minWeeks}
          max={defaults.maxWeeks}
          hint={`${defaults.minWeeks}–${defaults.maxWeeks} tuần.`}
          readOnly={dateLocked}
          lockedReason={dateLocked ? "Mùa đã xếp lịch nhiệm vụ." : undefined}
          error={errors.weeks?.message}
          {...form.register("weeks", { valueAsNumber: true })}
        />
        {startDate &&
          isMonday(startDate) &&
          weeks >= defaults.minWeeks &&
          weeks <= defaults.maxWeeks && (
            <p className={styles.summary} aria-live="polite">
              Kết thúc Chủ nhật {formatDate(seasonEndDate(startDate, weeks))} ({weeks} tuần,{" "}
              {weeks * 7} ngày).
            </p>
          )}
      </form>
    </Drawer>
  );
}
