"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Dialog, Select, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { ROLE_LABEL, type AdminRole } from "@/lib/auth/permissions";
import { MVP_ROLES, type AdminAccount } from "@/features/admins/types";
import styles from "./admins.module.css";

/** ADM-23 A3: đổi vai trò (BR-01 mỗi tài khoản một vai trò). Phiên đang đăng nhập bị thu hồi. */
export function ChangeRoleDialog({
  account,
  onClose,
  onSaved,
  onError,
}: {
  account: AdminAccount;
  onClose: () => void;
  onSaved: () => void;
  onError: (error: unknown) => void;
}) {
  const [role, setRole] = useState<string>(account.role);
  const change = useMutation({
    mutationFn: () =>
      unwrap(
        api.PUT("/admin/accounts/{id}/role", {
          params: { path: { id: account.id } },
          body: { role: role as "ADMIN" | "CONTENT" | "MODERATOR" },
        }),
      ),
    onSuccess: () => {
      toast({ tone: "success", title: `Đã đổi vai trò của ${account.email}.` });
      onSaved();
    },
    onError,
  });
  const options = MVP_ROLES.map((r: AdminRole) => ({ value: r, label: ROLE_LABEL[r] }));

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !change.isPending && onClose()}
      title="Đổi vai trò"
      description={`${account.fullName} (${account.email}) sẽ phải đăng nhập lại để dùng quyền mới.`}
      size="sm"
      actions={
        <>
          <Button variant="secondary" onClick={onClose} disabled={change.isPending}>
            Hủy
          </Button>
          <Button
            onClick={() => change.mutate()}
            loading={change.isPending}
            disabled={role === account.role}
          >
            Lưu
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        <Select
          label="Vai trò"
          placeholder="Chọn vai trò"
          value={role}
          onValueChange={setRole}
          options={options}
        />
      </div>
    </Dialog>
  );
}
