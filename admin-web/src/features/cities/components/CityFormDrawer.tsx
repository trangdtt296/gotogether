"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { useConfirmClose } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { Button, Drawer, Input, ConfirmDialog, Select, toast } from "@/components/ui";
import { listEmptyText, listPlaceholder } from "@/components/ui/Dropdown/listText";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { CITY_MSG, cityConfirm, cityMsg } from "@/features/cities/messages";
import {
  CITY_CODE_MAX,
  CITY_CODE_PATTERN,
  cityQueryKeys,
  type City,
  type CityDetail,
} from "@/features/cities/types";
import styles from "./cities.module.css";

const schema = z
  .object({
    code: z.string(),
    provinceCode: z.string().min(1, "Chọn tỉnh / thành."),
  })
  .superRefine((v, ctx) => {
    if (!CITY_CODE_PATTERN.test(v.code.trim().toUpperCase())) {
      ctx.addIssue({ code: "custom", path: ["code"], message: cityMsg("invalidCode") });
    }
  });
type FormInput = z.input<typeof schema>;
type Values = z.output<typeof schema>;

const FIELDS = ["code", "provinceCode"] as const;

export type CityFormMode = { kind: "create" } | { kind: "edit"; city: City };

/**
 * Thêm thành phố (A1) / sửa thông tin thành phố: mã (chỉ khi thêm), tỉnh / thành. Tên lấy theo tỉnh (BR-05).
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
          provinceCode: editing.provinceCode ?? "",
        }
      : {
          code: "",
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
                provinceCode: v.provinceCode,
              },
            }),
          )
        : unwrap(
            api.POST("/admin/cities", {
              body: {
                code: v.code.trim().toUpperCase(),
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
              placeholder={listPlaceholder(provinces, "Chọn tỉnh / thành")}
              emptyText={listEmptyText(provinces, "Chưa có tỉnh / thành nào")}
              hint="Người chơi thấy tên tỉnh này trong app; ranh giới tỉnh là vùng check-in."
              error={errors.provinceCode?.message}
              options={provinceOptions}
              ref={field.ref}
              value={field.value}
              onBlur={field.onBlur}
              onValueChange={field.onChange}
            />
          )}
        />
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
