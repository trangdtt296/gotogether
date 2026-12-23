"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Dialog, Textarea } from "@/components/ui";
import { isReasonValid, REASON_MAX, userTitle, type UserDetail } from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";
import { ActionError } from "./ActionError";
import styles from "./users.module.css";

/** Khóa (AC-01, MSG-A16-01) hoặc mở khóa (AC-02, A1) kèm lý do (V-01). */
export function LockDialog({
  user,
  onClose,
  onDone,
}: {
  user: UserDetail;
  onClose: () => void;
  onDone: (user: UserDetail) => void;
}) {
  const unlocking = user.status === "LOCKED";
  const [reason, setReason] = useState("");
  const [invalid, setInvalid] = useState(false);
  const save = useMutation({
    mutationFn: () => {
      const init = {
        params: { path: { userId: user.id } },
        body: { reason: reason.trim() },
      };
      return unwrap(
        unlocking
          ? api.POST("/admin/users/{userId}/unlock", init)
          : api.POST("/admin/users/{userId}/lock", init),
      );
    },
    onSuccess: onDone,
  });

  const msg = requireMsg("MSG-A16-01");
  const [cancel, lock] = msgButtons(msg);
  const submit = () => {
    if (isReasonValid(reason)) save.mutate();
    else setInvalid(true);
  };

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      dismissible={false}
      icon={unlocking ? undefined : "lock"}
      tone="danger"
      title={
        unlocking
          ? `Mở khóa tài khoản ${userTitle(user)}?`
          : fillMsgParams(msg.title, { "tên đăng nhập": userTitle(user) })
      }
      description={unlocking ? "Người dùng đăng nhập lại được ngay." : msg.body}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            {cancel}
          </Button>
          <Button onClick={submit} loading={save.isPending}>
            {unlocking ? "Mở khóa" : lock}
          </Button>
        </>
      }
    >
      <div className={styles.stack}>
        <ActionError error={save.error} onRetry={submit} />
        <Textarea
          name="reason"
          label="Lý do"
          required
          rows={3}
          maxLength={REASON_MAX}
          hint="10–300 ký tự. Chỉ đội vận hành thấy."
          error={invalid ? requireMsg("MSG-A16-05").body : undefined}
          value={reason}
          onChange={(e) => {
            setReason(e.target.value);
            setInvalid(false);
          }}
        />
      </div>
    </Dialog>
  );
}
