"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  DataTable,
  FilterPanel,
  Pagination,
  useClientTable,
  type Column,
  type RowAction,
} from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button, ConfirmDialog, Dialog, toast } from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { api, unwrap } from "@/lib/api/client";
import { ROLE_LABEL } from "@/lib/auth/permissions";
import { useCan, useSession } from "@/lib/auth/session-context";
import { formatDateTime } from "@/lib/format";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { ADMIN_MSG, lastAdminPopup } from "@/features/admins/messages";
import { ACCOUNT_STATUS, adminAccountKeys, type AdminAccount } from "@/features/admins/types";
import { AddAdminDialog } from "./AddAdminDialog";
import { ChangeRoleDialog } from "./ChangeRoleDialog";

/** Lời mời chưa kích hoạt: chưa đặt mật khẩu, chưa từng đăng nhập. */
const isUnusedInvite = (a: AdminAccount) => a.status === "INVITED" && !a.lastLoginAt;

/**
 * ADM-23 Tài khoản quản trị: mời, khóa / mở khóa, đổi vai trò, xóa, gửi lại lời mời. MVP chỉ có 3 vai
 * trò Quản trị / Nội dung / Kiểm duyệt (V-02 chưa cần). Còn thiếu: phạm vi tài trợ, xác thực 2 bước.
 */
export function AdminAccountsScreen() {
  const queryClient = useQueryClient();
  const router = useRouter();
  const canSeeLog = useCan("ADM-25");
  const myEmail = useSession().email.toLowerCase();
  // BR-05: không tự khóa, đổi vai trò, xóa chính mình (máy chủ cũng chặn, MSG-A23-04)
  const isMe = (a: AdminAccount) => a.email.toLowerCase() === myEmail;
  const [adding, setAdding] = useState(false);
  const [roleOf, setRoleOf] = useState<AdminAccount | null>(null);
  const [locking, setLocking] = useState<AdminAccount | null>(null);
  const [deleting, setDeleting] = useState<AdminAccount | null>(null);
  const [popup, setPopup] = useState(false);

  const list = useQuery({
    queryKey: adminAccountKeys.list,
    queryFn: () => unwrap(api.GET("/admin/accounts")),
  });
  const refresh = () => void queryClient.invalidateQueries({ queryKey: adminAccountKeys.list });

  // BR-03 / V-03: phải còn ít nhất 1 Quản trị đang hoạt động
  const onError = (error: unknown) => {
    setLocking(null);
    setDeleting(null);
    setRoleOf(null);
    if (isBusinessError(error)) {
      if (error.code === ADMIN_MSG.lastAdmin) {
        setPopup(true);
      } else {
        toast({
          tone: "danger",
          title: error.displayMessage ?? requireMsg(COMMON_MSG.serverBusy).body,
        });
      }
      refresh();
    }
  };

  const lock = useMutation({
    mutationFn: (a: AdminAccount) =>
      unwrap(api.POST("/admin/accounts/{id}/lock", { params: { path: { id: a.id } } })),
    onSuccess: (_, a) => {
      setLocking(null);
      toast({ tone: "success", title: `Đã khóa ${a.email}.` });
      refresh();
    },
    onError,
  });
  const unlock = useMutation({
    mutationFn: (a: AdminAccount) =>
      unwrap(api.POST("/admin/accounts/{id}/unlock", { params: { path: { id: a.id } } })),
    onSuccess: (_, a) => {
      toast({ tone: "success", title: `Đã mở khóa ${a.email}.` });
      refresh();
    },
    onError,
  });
  const remove = useMutation({
    mutationFn: (a: AdminAccount) =>
      unwrap(api.DELETE("/admin/accounts/{id}", { params: { path: { id: a.id } } })),
    onSuccess: (_, a) => {
      setDeleting(null);
      toast({ tone: "success", title: `Đã xóa ${a.email}.` });
      refresh();
    },
    onError,
  });
  const resend = useMutation({
    mutationFn: (a: AdminAccount) =>
      unwrap(api.POST("/admin/accounts/{id}/resend-invite", { params: { path: { id: a.id } } })),
    onSuccess: (_, a) => toast({ tone: "success", title: `Đã gửi lại lời mời tới ${a.email}.` }),
    onError,
  });

  const rowActions = (a: AdminAccount): RowAction[] => {
    const actions: RowAction[] = isMe(a) ? [] : manageActions(a);
    // ADM-25 A1
    if (canSeeLog) {
      actions.push({
        key: "log",
        label: "Xem nhật ký",
        icon: "clock",
        onSelect: () => router.push(auditLogHref("ADMIN_ACCOUNT", a.id)),
      });
    }
    return actions;
  };

  const manageActions = (a: AdminAccount): RowAction[] => {
    const actions: RowAction[] = [
      { key: "role", label: "Đổi vai trò", icon: "edit", onSelect: () => setRoleOf(a) },
    ];
    if (a.status === "INVITED") {
      actions.push({
        key: "resend",
        label: "Gửi lại lời mời",
        icon: "mail",
        onSelect: () => resend.mutate(a),
      });
    }
    if (a.status === "LOCKED") {
      actions.push({
        key: "unlock",
        label: "Mở khóa",
        icon: "check",
        onSelect: () => unlock.mutate(a),
      });
    } else if (a.status !== "DISABLED") {
      actions.push({
        key: "lock",
        label: "Khóa",
        icon: "lock",
        tone: "danger",
        onSelect: () => setLocking(a),
      });
    }
    actions.push({
      key: "delete",
      label: "Xóa",
      icon: "trash",
      tone: "danger",
      onSelect: () => setDeleting(a),
    });
    return actions;
  };

  const columns: Column<AdminAccount>[] = [
    {
      key: "email",
      header: "Email",
      sortValue: (a) => a.email,
      cell: (a) => (isMe(a) ? `${a.email} (bạn)` : a.email),
    },
    { key: "fullName", header: "Họ tên", sortValue: (a) => a.fullName, cell: (a) => a.fullName },
    {
      key: "role",
      header: "Vai trò",
      width: 160,
      sortValue: (a) => ROLE_LABEL[a.role],
      cell: (a) => ROLE_LABEL[a.role],
    },
    {
      key: "status",
      header: "Trạng thái",
      width: 140,
      sortValue: (a) => ACCOUNT_STATUS[a.status].label,
      cell: (a) => (
        <Badge tone={ACCOUNT_STATUS[a.status].tone}>{ACCOUNT_STATUS[a.status].label}</Badge>
      ),
    },
    {
      key: "lastLoginAt",
      header: "Đăng nhập gần nhất",
      width: 190,
      sortValue: (a) => a.lastLoginAt ?? "",
      cell: (a) => (a.lastLoginAt ? formatDateTime(a.lastLoginAt) : "—"),
    },
  ];

  const view = useClientTable(list.data, {
    columns,
    searchText: (a) => `${a.email} ${a.fullName}`,
  });

  const loadError = list.error && errorMessageOf(list.error);

  const addButton = (
    <Button icon="plus" onClick={() => setAdding(true)}>
      Thêm tài khoản
    </Button>
  );
  const info = lastAdminPopup();

  return (
    <>
      <PageHeader
        title="Tài khoản quản trị"
        description="Mời quản trị viên, đổi vai trò và khóa tài khoản. Mỗi tài khoản có một vai trò."
        actions={addButton}
      />
      <FilterPanel
        {...view.filterPanel}
        search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm email, họ tên" }}
      />
      <DataTable
        {...view.table}
        label="Tài khoản quản trị"
        columns={columns}
        getRowId={(a) => String(a.id)}
        loading={list.isPending}
        error={loadError ? { message: loadError, onRetry: () => list.refetch() } : undefined}
        empty={{
          title: "Chưa có tài khoản nào",
          description: "Mời quản trị viên đầu tiên bằng email.",
          action: addButton,
        }}
        rowActions={rowActions}
      />
      <Pagination {...view.pagination} />

      {adding && (
        <AddAdminDialog
          onClose={() => setAdding(false)}
          onSaved={() => {
            setAdding(false);
            refresh();
          }}
        />
      )}
      {roleOf && (
        <ChangeRoleDialog
          account={roleOf}
          onClose={() => setRoleOf(null)}
          onSaved={() => {
            setRoleOf(null);
            refresh();
          }}
          onError={onError}
        />
      )}
      {locking && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !lock.isPending && setLocking(null)}
          title="Khóa tài khoản"
          description={`${locking.fullName} (${locking.email}) sẽ bị đăng xuất và không đăng nhập được cho tới khi mở khóa.`}
          cancelLabel="Hủy"
          confirmLabel="Khóa"
          loading={lock.isPending}
          onConfirm={() => lock.mutate(locking)}
        />
      )}
      {deleting && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !remove.isPending && setDeleting(null)}
          title={isUnusedInvite(deleting) ? "Xóa lời mời" : "Xóa tài khoản"}
          description={
            isUnusedInvite(deleting)
              ? `Xóa tài khoản ${deleting.email}? Link mời đã gửi sẽ không dùng được nữa.`
              : `${deleting.fullName} (${deleting.email}) sẽ bị đăng xuất ngay và không đăng nhập được nữa. Không khôi phục được, muốn dùng lại phải mời lại từ đầu. Nhật ký thao tác vẫn được giữ.`
          }
          cancelLabel="Hủy"
          confirmLabel="Xóa"
          loading={remove.isPending}
          onConfirm={() => remove.mutate(deleting)}
        />
      )}
      {popup && (
        <Dialog
          open
          onOpenChange={(open) => !open && setPopup(false)}
          title={info.title || "Không thực hiện được"}
          description={info.body}
          size="sm"
          icon="warning"
          tone="warning"
          actions={<Button onClick={() => setPopup(false)}>{info.close}</Button>}
        />
      )}
    </>
  );
}
