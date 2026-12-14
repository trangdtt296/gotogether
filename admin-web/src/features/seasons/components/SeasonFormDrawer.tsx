"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { Banner, Button, ConfirmDialog, Drawer, Input, Select, toast } from "@/components/ui";
import { formatDate, seasonEndDate, suggestedStartDate, today } from "@/features/seasons/dates";
import { publishConfirm, SEASON_MSG, seasonToast } from "@/features/seasons/messages";
import { SEASON_NAME_MAX, type Season, type SeasonDefaults } from "@/features/seasons/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import styles from "./seasons.module.css";

const schema = ({ minWeeks, maxWeeks }: SeasonDefaults) =>
  z.object({
    cityId: z.number({ error: "Chọn thành phố." }),
    name: z.string().trim().min(1, "Nhập tên mùa.").max(SEASON_NAME_MAX),
    // V-01: chồng lấn, khoảng cách giữa các mùa do máy chủ kiểm tra
    startDate: z.string().min(1, "Chọn ngày bắt đầu."),
    weeks: z
      .number({ error: `Nhập số tuần từ ${minWeeks} đến ${maxWeeks}.` })
      .int("Số tuần là số nguyên.")
      .min(minWeeks, `Mùa tối thiểu ${minWeeks} tuần.`)
      .max(maxWeeks, `Mùa tối đa ${maxWeeks} tuần.`),
    // Chỉ có ở form tạo: người dùng phải chọn, không mặc định
    status: z.enum(["DRAFT", "PUBLISH"], { error: "Chọn trạng thái." }).optional(),
  });
type Values = z.infer<ReturnType<typeof schema>>;

export type SeasonFormMode = { kind: "create" } | { kind: "edit"; season: Season };

/** Biểu mẫu tạo mùa (AC-01); sửa mùa Nháp, Sắp diễn ra, rút ngắn mùa Đang chạy (AC-04). */
export function SeasonFormDrawer({
  mode,
  defaults,
  cities,
  seasons,
  onClose,
  onSaved,
}: {
  mode: SeasonFormMode;
  defaults: SeasonDefaults;
  cities: { id: number; name: string }[];
  /** Mùa đã có, mới nhất trước: dùng để gợi ý ngày bắt đầu theo thành phố. */
  seasons: Season[];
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
  /** Giá trị chờ xác nhận khi tạo và công bố ngay (không đưa về Nháp được). */
  const [publishing, setPublishing] = useState<Values | null>(null);
  const form = useForm<Values>({
    resolver: zodResolver(schema(limits)),
    defaultValues: {
      cityId: editing?.cityId,
      name: editing?.name ?? "",
      startDate: editing?.startDate ?? "",
      weeks: editing?.weeks ?? defaults.defaultWeeks,
      status: undefined,
    },
  });
  const startDate = useWatch({ control: form.control, name: "startDate" });

  const save = useMutation({
    mutationFn: ({ status, ...values }: Values) => {
      const body = { ...values, publish: status === "PUBLISH" };
      return editing
        ? unwrap(api.PUT("/admin/seasons/{id}", { params: { path: { id: editing.id } }, body }))
        : unwrap(api.POST("/admin/seasons", { body }));
    },
    onSuccess: (season) => {
      toast({ tone: "success", title: seasonToast("saved", season.name) });
      onSaved();
    },
    onError: (error) => {
      setPending(null);
      setPublishing(null);
      applyApiErrorToForm(error, form.setError, {
        fields: ["cityId", "name", "startDate", "weeks"],
        codeToField: { [SEASON_MSG.invalidStartDate]: "startDate" },
      });
    },
  });
  // Gợi ý nối tiếp mùa cuối của thành phố vừa chọn, trừ khi người dùng đã tự nhập ngày
  const suggestStart = (cityId: number) => {
    if (form.getFieldState("startDate").isDirty) return;
    const lastEnd = seasons.find((s) => s.cityId === cityId && s.status !== "CANCELLED")?.endDate;
    form.setValue("startDate", lastEnd ? suggestedStartDate(lastEnd) : "");
  };
  const submit = (v: Values) => {
    if (!editing && !v.status) {
      form.setError("status", { message: "Chọn trạng thái." });
    } else if (!editing && v.status === "PUBLISH") setPublishing(v);
    else if (running && v.weeks < editing.weeks) setPending(v);
    else save.mutate(v);
  };
  const weeks = useWatch({ control: form.control, name: "weeks" });
  const { requestClose, dialog: leaveDialog } = useConfirmClose(form.formState.isDirty, onClose);
  const errors = form.formState.errors;
  const status = useWatch({ control: form.control, name: "status" });
  // Công bố ngay mà ngày bắt đầu đã tới thì mùa chạy luôn
  const startsNow = !!startDate && startDate <= today();
  const publishAsk =
    publishing &&
    publishConfirm(
      publishing.name,
      publishing.startDate < today() ? formatDate(publishing.startDate) : null,
    );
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
        <Controller
          control={form.control}
          name="cityId"
          render={({ field }) => (
            <Select
              label="Thành phố"
              required
              placeholder="Chọn thành phố"
              options={cities.map((c) => ({ value: String(c.id), label: c.name }))}
              value={field.value === undefined ? "" : String(field.value)}
              onValueChange={(v) => {
                field.onChange(Number(v));
                suggestStart(Number(v));
              }}
              lockedReason={editing ? "Không đổi được thành phố của mùa." : undefined}
              error={errors.cityId?.message}
            />
          )}
        />
        <Input
          label="Tên mùa"
          required
          maxLength={SEASON_NAME_MAX}
          hint={`Tối đa ${SEASON_NAME_MAX} ký tự.`}
          error={errors.name?.message}
          {...form.register("name")}
        />
        <Input
          label="Ngày bắt đầu"
          type="date"
          required
          hint="Không trùng mùa khác của thành phố này. Mỗi tuần tính 7 ngày từ ngày này."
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
        {!editing && (
          <Controller
            control={form.control}
            name="status"
            render={({ field }) => (
              <Select
                label="Trạng thái"
                required
                placeholder="Chọn trạng thái"
                options={[
                  { value: "DRAFT", label: "Nháp (app chưa thấy)" },
                  {
                    value: "PUBLISH",
                    label: `${startsNow ? "Đang chạy" : "Sắp diễn ra"} (công bố ngay)`,
                  },
                ]}
                value={field.value ?? ""}
                onValueChange={(v) => {
                  field.onChange(v);
                  form.clearErrors("status");
                }}
                error={errors.status?.message}
              />
            )}
          />
        )}
        {status === "DRAFT" && (
          <Banner tone="info">Bản Nháp: app chưa thấy cho tới khi bạn Công bố.</Banner>
        )}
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
      {publishing && publishAsk && (
        <ConfirmDialog
          open
          onOpenChange={(open) => !open && !save.isPending && setPublishing(null)}
          title={publishAsk.title}
          description={publishAsk.body}
          cancelLabel={publishAsk.cancel}
          confirmLabel={publishAsk.confirm}
          loading={save.isPending}
          onConfirm={() => save.mutate(publishing)}
        />
      )}
      {leaveDialog}
    </Drawer>
  );
}
