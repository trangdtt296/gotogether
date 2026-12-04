"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { Button, Dialog, Input, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { requireMsg } from "@/lib/messages";
import {
  newPasswordSchema,
  PASSWORD_MAX_LENGTH,
  PASSWORD_RULE_HINT,
} from "@/features/auth/password-rule";
import { AUTH_MSG, authMsg } from "@/features/auth/messages";
import styles from "./auth.module.css";

const schema = z
  .object({
    currentPassword: z.string().min(1, authMsg("passwordRequired")),
    newPassword: newPasswordSchema,
    confirmPassword: z.string().min(1, authMsg("confirmMismatch")),
  })
  .refine((v) => v.newPassword === v.confirmPassword, {
    path: ["confirmPassword"],
    message: authMsg("confirmMismatch"), // MSG-A01-15
  })
  // A3: mật khẩu mới khác mật khẩu cũ (máy chủ kiểm tra lại)
  .refine((v) => v.newPassword !== v.currentPassword, {
    path: ["newPassword"],
    message: authMsg("samePassword"), // MSG-A01-13
  });
type Values = z.infer<typeof schema>;

const CHANGED_MSG = requireMsg(AUTH_MSG.passwordChanged);

const FIELDS = ["currentPassword", "newPassword", "confirmPassword"] as const;

/**
 * ADM-01 A3 Đổi mật khẩu của tôi (menu tài khoản góc trên phải). Thành công thì các phiên khác bị
 * đăng xuất, máy chủ gửi email thông báo bảo mật và ghi nhật ký (ADM-25).
 */
export function ChangePasswordDialog({ onClose }: { onClose: () => void }) {
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { currentPassword: "", newPassword: "", confirmPassword: "" },
  });
  const change = useMutation({
    mutationFn: (v: Values) =>
      unwrap(
        api.PUT("/admin/me/password", {
          body: { currentPassword: v.currentPassword, newPassword: v.newPassword },
        }),
      ),
    onSuccess: () => {
      toast({
        tone: "success",
        title: CHANGED_MSG.title, // MSG-A01-16
        description: CHANGED_MSG.body,
      });
      onClose();
    },
    onError: (error) => {
      applyApiErrorToForm(error, form.setError, {
        fields: FIELDS,
        codeToField: {
          [AUTH_MSG.currentPasswordWrong]: "currentPassword",
          [AUTH_MSG.samePassword]: "newPassword",
          [AUTH_MSG.passwordRule]: "newPassword",
        },
      });
    },
  });
  const errors = form.formState.errors;

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !change.isPending && onClose()}
      title="Đổi mật khẩu"
      size="sm"
      actions={
        <>
          <Button variant="secondary" onClick={onClose} disabled={change.isPending}>
            Hủy
          </Button>
          <Button type="submit" form="change-password-form" loading={change.isPending}>
            Lưu mật khẩu
          </Button>
        </>
      }
    >
      <form
        id="change-password-form"
        className={styles.form}
        noValidate
        onSubmit={form.handleSubmit((v) => change.mutate(v))}
      >
        <FormRootError errors={errors} />
        <Input
          label="Mật khẩu hiện tại"
          type="password"
          autoComplete="current-password"
          maxLength={PASSWORD_MAX_LENGTH}
          autoFocus
          required
          error={errors.currentPassword?.message}
          {...form.register("currentPassword")}
        />
        <Input
          label="Mật khẩu mới"
          type="password"
          autoComplete="new-password"
          maxLength={PASSWORD_MAX_LENGTH}
          required
          hint={PASSWORD_RULE_HINT}
          error={errors.newPassword?.message}
          {...form.register("newPassword")}
        />
        <Input
          label="Nhập lại mật khẩu mới"
          type="password"
          autoComplete="new-password"
          maxLength={PASSWORD_MAX_LENGTH}
          required
          error={errors.confirmPassword?.message}
          {...form.register("confirmPassword")}
        />
      </form>
    </Dialog>
  );
}
