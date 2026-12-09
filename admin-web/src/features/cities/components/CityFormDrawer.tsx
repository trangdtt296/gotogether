"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { Button, Drawer, Input, ConfirmDialog, Select, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { CITY_MSG, cityConfirm, cityMsg } from "@/features/cities/messages";
import {
  CITY_CODE_MAX,
  CITY_CODE_PATTERN,
  CITY_NAME_MAX,
  CITY_NAME_MIN,
  CITY_SHORT_NAME_MAX,
  CITY_SORT_ORDER_MAX,
  cityQueryKeys,
  type City,
  type CityDetail,
} from "@/features/cities/types";
import styles from "./cities.module.css";

const schema = z
  .object({
    code: z.string(),
    // V-02: 2–40 ký tự (trùng tên do máy chủ kiểm tra, MSG-A18-04)
    name: z
      .string()
      .trim()
      .min(CITY_NAME_MIN, cityMsg("invalidName"))
      .max(CITY_NAME_MAX, cityMsg("invalidName")),
    shortName: z.string().trim().min(1, "Nhập tên ngắn.").max(CITY_SHORT_NAME_MAX),
    sortOrder: z.coerce
      .number<string>()
      .int("Thứ tự là số nguyên từ 1.")
      .min(1, "Thứ tự là số nguyên từ 1.")
      .max(CITY_SORT_ORDER_MAX, `Thứ tự tối đa ${CITY_SORT_ORDER_MAX}.`),
    provinceCode: z.string().min(1, "Chọn tỉnh / thành."),
  })
  .superRefine((v, ctx) => {
    if (!CITY_CODE_PATTERN.test(v.code.trim().toUpperCase())) {
      ctx.addIssue({ code: "custom", path: ["code"], message: cityMsg("invalidCode") });
    }
  });
type FormInput = z.input<typeof schema>;
type Values = z.output<typeof schema>;

const FIELDS = ["code", "name", "shortName", "sortOrder", "provinceCode"] as const;

export type CityFormMode = { kind: "create"; nextSortOrder: number } | { kind: "edit"; city: City };

/**
 * Thêm thành phố (A1) / sửa thông tin thành phố: mã (chỉ khi thêm), tên, tên ngắn, thứ tự, trạng
 * tỉnh / thành.
 */
export function CityFormDrawer({
  mode,
  onClose,
  onSaved,
}: {
  mode: CityFormMode;
  onClose: () => void;
  onSaved: (city: CityDetail) => void;
}) {
  const editing = mode.kind === "edit" ? mode.city : null;
  const form = useForm<FormInput, unknown, Values>({
    resolver: zodResolver(schema),
    defaultValues: editing
      ? {
          code: editing.code,
          name: editing.name,
          shortName: editing.shortName,
          sortOrder: String(editing.sortOrder),
          provinceCode: editing.provinceCode ?? "",
        }
      : {
          code: "",
          name: "",
          shortName: "",
          sortOrder: String(mode.kind === "create" ? mode.nextSortOrder : 1),
          provinceCode: "",
        },
  });
  const provinces = useQuery({
    queryKey: cityQueryKeys.provinces,
    queryFn: () => unwrap(api.GET("/admin/provinces")),
  });
  /** Giá trị chờ xác nhận khi đổi tỉnh (MSG-A18-01). */
  const [pendingSave, setPendingSave] = useState<Values | null>(null);

  const save = useMutation({
    mutationFn: (v: Values) =>
      editing
        ? unwrap(
            api.PUT("/admin/cities/{id}", {
              params: { path: { id: editing.id } },
              body: {
                name: v.name,
                shortName: v.shortName,
                sortOrder: v.sortOrder,
                provinceCode: v.provinceCode,
              },
            }),
          )
        : unwrap(
            api.POST("/admin/cities", {
              body: {
                code: v.code.trim().toUpperCase(),
                name: v.name,
                shortName: v.shortName,
                sortOrder: v.sortOrder,
                provinceCode: v.provinceCode,
              },
            }),
          ),
    onSuccess: (city) => {
      toast({ tone: "success", title: cityMsg("saved", { "thành phố": city.name }) }); // MSG-A18-09
      onSaved(city);
    },
    onError: (error) => {
      setPendingSave(null);
      applyApiErrorToForm(error, form.setError, {
        fields: FIELDS,
        codeToField: {
          [CITY_MSG.invalidName]: "name",
          [CITY_MSG.invalidCode]: "code",
          [CITY_MSG.invalidProvince]: "provinceCode",
        },
      });
    },
  });
  const { requestClose, dialog: leaveDialog } = useConfirmClose(form.formState.isDirty, onClose);
  const errors = form.formState.errors;
  const formId = "city-form";

  // BR-01: mỗi tỉnh chỉ thuộc một thành phố
  const provinceOptions = (provinces.data ?? []).map((p) => {
    const taken = p.cityId != null && p.cityId !== editing?.id;
    return { value: p.code, label: taken ? `${p.name} (đã dùng)` : p.name, disabled: taken };
  });

  // BR-03: đổi tỉnh của thành phố đã có thì xác nhận trước (vùng check-in thay đổi)
  const submit = (v: Values) => {
    if (editing && v.provinceCode !== editing.provinceCode) setPendingSave(v);
    else save.mutate(v);
  };
  const confirm = editing && cityConfirm("confirmSaveBoundary", { "thành phố": editing.name });

  return (
    <Drawer
      open
      onOpenChange={(open) => !open && !save.isPending && requestClose()}
      title={editing ? `Sửa ${editing.name}` : "Thêm thành phố"}
      footer={
        <>
          <Button variant="secondary" onClick={requestClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button type="submit" form={formId} loading={save.isPending}>
            {editing ? "Lưu" : "Thêm thành phố"}
          </Button>
        </>
      }
    >
      <form id={formId} className={styles.form} noValidate onSubmit={form.handleSubmit(submit)}>
        <FormRootError errors={errors} />
        <Input
          label="Mã"
          required={!editing}
          maxLength={CITY_CODE_MAX}
          autoComplete="off"
          className={styles.codeInput}
          hint={
            editing ? undefined : "Chữ in hoa không dấu và số, vd HP. Không đổi được sau khi thêm."
          }
          lockedReason={editing ? "Mã không đổi được sau khi thêm." : undefined}
          readOnly={Boolean(editing)}
          autoFocus={!editing}
          error={errors.code?.message}
          {...form.register("code", {
            setValueAs: (v: string) => v.toUpperCase(),
          })}
        />
        <Controller
          control={form.control}
          name="provinceCode"
          render={({ field }) => (
            <Select
              label="Tỉnh / thành"
              required
              placeholder={provinces.isPending ? "Đang tải…" : "Chọn tỉnh / thành"}
              hint="Ranh giới tỉnh (sau sáp nhập) là vùng check-in của thành phố."
              error={errors.provinceCode?.message}
              options={provinceOptions}
              ref={field.ref}
              value={field.value}
              onBlur={field.onBlur}
              onValueChange={(code) => {
                field.onChange(code);
                // Thêm mới: điền sẵn tên theo tỉnh, vẫn sửa được
                const p = provinces.data?.find((x) => x.code === code);
                if (!editing && p && !form.getFieldState("name").isDirty) {
                  form.setValue("name", p.shortName);
                }
              }}
            />
          )}
        />
        <Input
          label="Tên"
          required
          maxLength={CITY_NAME_MAX}
          autoFocus={Boolean(editing)}
          hint={`${CITY_NAME_MIN}–${CITY_NAME_MAX} ký tự, không trùng thành phố khác.`}
          error={errors.name?.message}
          {...form.register("name")}
        />
        <div className={styles.formRow}>
          <Input
            label="Tên ngắn"
            required
            maxLength={CITY_SHORT_NAME_MAX}
            hint="Hiện ở chỗ hẹp, vd HN."
            error={errors.shortName?.message}
            {...form.register("shortName")}
          />
          <Input
            label="Thứ tự hiển thị"
            required
            type="number"
            inputMode="numeric"
            min={1}
            max={CITY_SORT_ORDER_MAX}
            hint="Số nhỏ hiện trước."
            error={errors.sortOrder?.message}
            {...form.register("sortOrder")}
          />
        </div>
      </form>
      {pendingSave && confirm && (
        <ConfirmDialog
          open
          onOpenChange={(open) => !open && !save.isPending && setPendingSave(null)}
          title={confirm.title}
          description={confirm.body}
          cancelLabel={confirm.cancel}
          confirmLabel={confirm.confirm}
          loading={save.isPending}
          onConfirm={() => save.mutate(pendingSave)}
        />
      )}
      {leaveDialog}
    </Drawer>
  );
}
