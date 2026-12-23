"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { Controller, useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { Button, Dialog, Input, Select, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { authMsg } from "@/features/auth/messages";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { ROLE_LABEL } from "@/lib/auth/permissions";
import { ADMIN_MSG } from "@/features/admins/messages";
import { EMAIL_MAX, FULL_NAME_MAX, MVP_ROLES } from "@/features/admins/types";
import styles from "./admins.module.css";

const schema = z.object({
  email: z
    .string()
    .trim()
    .min(1, authMsg("emailRequired")) // MSG-A01-08
    .max(EMAIL_MAX)
    .pipe(z.email(authMsg("emailInvalid"))), // MSG-A01-10
  fullName: z.string().trim().min(1, "Nhập họ tên.").max(FULL_NAME_MAX),
  role: z.enum(["ADMIN", "CONTENT", "MODERATOR"]),
});
type Values = z.infer<typeof schema>;

const FIELDS = ["email", "fullName", "role"] as const;

/** ADM-23 A1: mời quản trị viên mới; máy chủ gửi email có link đặt mật khẩu, hạn 24 giờ. */
export function AddAdminDialog({ onClose, onSaved }: { onClose: () => void; onSaved: () => void }) {
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { email: "", fullName: "", role: "CONTENT" },
  });
  const invite = useMutation({
    mutationFn: (v: Values) => unwrap(api.POST("/admin/accounts", { body: v })),
    onSuccess: (account) => {
      toast({ tone: "success", title: `Đã gửi lời mời tới ${account.email}.` });
      onSaved();
    },
    onError: (error) =>
      applyApiErrorToForm(error, form.setError, {
        fields: FIELDS,
        codeToField: {
          [ADMIN_MSG.emailTaken]: "email", // MSG-A23-01, V-01
          [authMsg("emailRequired")]: "email",
          [authMsg("emailInvalid")]: "email",
        },
      }),
  });
  const errors = form.formState.errors;

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !invite.isPending && onClose()}
      title="Thêm tài khoản quản trị"
      description="Người được mời nhận email có link đặt mật khẩu, hạn 24 giờ."
      size="sm"
      actions={
        <>
          <Button variant="secondary" onClick={onClose} disabled={invite.isPending}>
            Hủy
          </Button>
          <Button type="submit" form="add-admin-form" loading={invite.isPending}>
            Gửi lời mời
          </Button>
        </>
      }
    >
      <form
        id="add-admin-form"
        className={styles.form}
        noValidate
        onSubmit={form.handleSubmit((v) => invite.mutate(v))}
      >
        <FormRootError errors={errors} />
        <Input
          label="Email"
          type="email"
          autoComplete="off"
          maxLength={EMAIL_MAX}
          autoFocus
          required
          error={errors.email?.message}
          {...form.register("email")}
        />
        <Input
          label="Họ tên"
          autoComplete="off"
          maxLength={FULL_NAME_MAX}
          required
          error={errors.fullName?.message}
          {...form.register("fullName")}
        />
        <Controller
          control={form.control}
          name="role"
          render={({ field }) => (
            <Select
              label="Vai trò"
              placeholder="Chọn vai trò"
              required
              value={field.value}
              onValueChange={field.onChange}
              options={MVP_ROLES.map((r) => ({ value: r, label: ROLE_LABEL[r] }))}
            />
          )}
        />
      </form>
    </Dialog>
  );
}
