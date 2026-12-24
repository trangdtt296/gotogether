"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Dialog, Input, Textarea } from "@/components/ui";
import { isNameLengthValid, NAME_MAX, type GroupDetail } from "@/features/groups/labels";
import { ActionError } from "@/features/users/components/ActionError";
import { isReasonValid, REASON_MAX } from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { ApiError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import styles from "./groups.module.css";

export type GroupAction = "rename" | "hideAvatar";

/** AC-01, A1: đặt lại tên hoặc ẩn ảnh nhóm vi phạm, kèm lý do (V-02). */
export function GroupActionDialog({
  group,
  action,
  onClose,
  onDone,
}: {
  group: GroupDetail;
  action: GroupAction;
  onClose: () => void;
  onDone: (group: GroupDetail) => void;
}) {
  const renaming = action === "rename";
  const [name, setName] = useState("");
  const [reason, setReason] = useState("");
  const [invalid, setInvalid] = useState({ name: false, reason: false });
  const save = useMutation({
    mutationFn: () => {
      const params = { path: { groupId: group.id } };
      const text = reason.trim();
      return unwrap(
        renaming
          ? api.POST("/admin/groups/{groupId}/rename", {
              params,
              body: { name: name.trim(), reason: text },
            })
          : api.POST("/admin/groups/{groupId}/hide-avatar", { params, body: { reason: text } }),
      );
    },
    onSuccess: onDone,
  });

  const submit = () => {
    const next = { name: renaming && !isNameLengthValid(name), reason: !isReasonValid(reason) };
    setInvalid(next);
    if (!next.name && !next.reason) save.mutate();
  };
  // V-01: từ cấm, ký tự lạ do máy chủ báo, vẫn hiện ngay dưới ô tên
  const nameRejected = save.error instanceof ApiError && save.error.code === "MSG-A17-02";

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      dismissible={false}
      tone="danger"
      title={renaming ? `Đặt lại tên nhóm “${group.name}”?` : `Ẩn ảnh nhóm “${group.name}”?`}
      description={
        renaming
          ? "Tên mới hiện ngay trên app. Trưởng nhóm nhận thông báo và vẫn tự đổi tên được."
          : "Nhóm dùng ảnh mặc định. Trưởng nhóm nhận thông báo và vẫn chọn được ảnh khác."
      }
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Hủy
          </Button>
          <Button onClick={submit} loading={save.isPending}>
            {renaming ? "Đặt lại tên" : "Ẩn ảnh nhóm"}
          </Button>
        </>
      }
    >
      <div className={styles.stack}>
        <ActionError
          error={nameRejected ? undefined : save.error}
          onRetry={submit}
          code="MSG-A17-01"
        />
        {renaming && (
          <Input
            name="name"
            label="Tên mới"
            required
            maxLength={NAME_MAX}
            autoComplete="off"
            hint="2–30 ký tự, không chứa từ cấm."
            error={invalid.name || nameRejected ? requireMsg("MSG-A17-02").body : undefined}
            value={name}
            onChange={(e) => {
              setName(e.target.value);
              setInvalid((v) => ({ ...v, name: false }));
              if (nameRejected) save.reset();
            }}
          />
        )}
        <Textarea
          name="reason"
          label="Lý do"
          required
          rows={3}
          maxLength={REASON_MAX}
          hint="10–300 ký tự. Chỉ đội vận hành thấy."
          error={invalid.reason ? requireMsg("MSG-A17-03").body : undefined}
          value={reason}
          onChange={(e) => {
            setReason(e.target.value);
            setInvalid((v) => ({ ...v, reason: false }));
          }}
        />
      </div>
    </Dialog>
  );
}
