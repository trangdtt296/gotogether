"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import {
  Button,
  Drawer,
  Field,
  Input,
  RadioGroup,
  ConfirmDialog,
  Select,
  toast,
} from "@/components/ui";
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
  CITY_STATUS,
  cityQueryKeys,
  type City,
  type CityDetail,
  type CityStatus,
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
    status: z.enum(["ACTIVE", "HIDDEN"]),
    provinceCode: z.string().min(1, "Chọn tỉnh / thành."),
  })
  .superRefine((v, ctx) => {
    if (!CITY_CODE_PATTERN.test(v.code.trim().toUpperCase())) {
      ctx.addIssue({ code: "custom", path: ["code"], message: cityMsg("invalidCode") });
    }
  });
type FormInput = z.input<typeof schema>;
type Values = z.output<typeof schema>;

const FIELDS = ["code", "name", "shortName", "sortOrder", "status", "provinceCode"] as const;

export type CityFormMode = { kind: "create"; nextSortOrder: number } | { kind: "edit"; city: City };

/**
 * Thêm thành phố (A1) / sửa thông tin thành phố: mã (chỉ khi thêm), tên, tên ngắn, thứ tự, trạng
 * thái, tỉnh / thành. Thành phố mới luôn Tạm ẩn.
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
          status: editing.status,
          provinceCode: editing.provinceCode ?? "",
        }
      : {
          code: "",
          name: "",
          shortName: "",
          sortOrder: String(mode.kind === "create" ? mode.nextSortOrder : 1),
          status: "HIDDEN",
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
                status: v.status,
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
  const errors = form.formState.errors;
  const formId = "city-form";

  const statusOptions = (Object.keys(CITY_STATUS) as CityStatus[]).map((s) => ({
    value: s,
    label: CITY_STATUS[s].label,
  }));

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
      onOpenChange={(open) => !open && !save.isPending && onClose()}
      title={editing ? `Sửa ${editing.name}` : "Thêm thành phố"}
      description={
        editing
          ? undefined
          : "Thành phố mới ở trạng thái Tạm ẩn. Bật Đang hoạt động ở mục Sửa; tuần chưa có đủ nhiệm vụ, app báo nhiệm vụ đang được cập nhật."
      }
      footer={
        <>
          <Button variant="secondary" onClick={onClose} disabled={save.isPending}>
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
              name={field.name}
              value={field.value}
              onBlur={field.onBlur}
              onChange={(e) => {
                field.onChange(e.target.value);
                // Thêm mới: điền sẵn tên theo tỉnh, vẫn sửa được
                const p = provinces.data?.find((x) => x.code === e.target.value);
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
        {editing ? (
          <Field
            label="Trạng thái"
            hint="Tạm ẩn: không hiện ở Tạo hồ sơ, Chọn thành phố, Tạo nhóm trong app."
            error={errors.status?.message}
          >
            {() => (
              <Controller
                control={form.control}
                name="status"
                render={({ field }) => (
                  <RadioGroup
                    aria-label="Trạng thái"
                    value={field.value}
                    onValueChange={field.onChange}
                    options={statusOptions}
                    orientation="horizontal"
                  />
                )}
              />
            )}
          </Field>
        ) : (
          <Field label="Trạng thái" lockedReason="Thành phố mới luôn ở trạng thái Tạm ẩn.">
            {() => <span className={styles.staticValue}>{CITY_STATUS.HIDDEN.label}</span>}
          </Field>
        )}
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
    </Drawer>
  );
}
