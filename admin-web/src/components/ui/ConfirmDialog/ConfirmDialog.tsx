"use client";

import { useState } from "react";
import { Button } from "@/components/ui/Button/Button";
import { Dialog } from "@/components/ui/Dialog/Dialog";
import { Input, Textarea } from "@/components/ui/Input/Input";
import styles from "./ConfirmDialog.module.css";

export interface ConfirmDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  /** Hệ quả của hành động (lấy từ MSG). */
  description: React.ReactNode;
  confirmLabel: string;
  cancelLabel?: string;
  /** Hành động phá hủy: nút đỏ, không đóng khi bấm ra ngoài. */
  destructive?: boolean;
  /** Phải gõ đúng chuỗi này mới bật nút xác nhận (ADM-15/16). */
  requireTyping?: string;
  /** Phải nhập lý do (gửi kèm onConfirm). */
  requireReason?: { label: string; minLength?: number };
  loading?: boolean;
  onConfirm: (reason?: string) => void;
}

/**
 * Hộp thoại xác nhận dùng chung cho mọi hành động phá hủy / nhạy cảm (design system · Next.js).
 * Hành động thật vẫn do backend kiểm tra và ghi admin_audit_log (ADM-25).
 */
export function ConfirmDialog({
  open,
  onOpenChange,
  title,
  description,
  confirmLabel,
  cancelLabel = "Hủy",
  destructive,
  requireTyping,
  requireReason,
  loading,
  onConfirm,
}: ConfirmDialogProps) {
  const [typed, setTyped] = useState("");
  const [reason, setReason] = useState("");
  const typingOk = !requireTyping || typed.trim() === requireTyping;
  const reasonOk = !requireReason || reason.trim().length >= (requireReason.minLength ?? 1);

  const change = (next: boolean) => {
    if (!next) {
      setTyped("");
      setReason("");
    }
    onOpenChange(next);
  };

  return (
    <Dialog
      open={open}
      onOpenChange={change}
      title={title}
      description={description}
      icon={destructive ? "warning" : undefined}
      tone={destructive ? "danger" : "info"}
      dismissible={!destructive}
      actions={
        <>
          <Button variant="secondary" onClick={() => change(false)} disabled={loading}>
            {cancelLabel}
          </Button>
          <Button
            variant={destructive ? "destructive" : "primary"}
            disabled={!typingOk || !reasonOk}
            loading={loading}
            onClick={() => onConfirm(requireReason ? reason.trim() : undefined)}
          >
            {confirmLabel}
          </Button>
        </>
      }
    >
      {(requireTyping || requireReason) && (
        <div className={styles.fields}>
          {requireReason && (
            <Textarea
              label={requireReason.label}
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              required
            />
          )}
          {requireTyping && (
            <Input
              label={`Gõ "${requireTyping}" để xác nhận`}
              value={typed}
              onChange={(e) => setTyped(e.target.value)}
              autoComplete="off"
            />
          )}
        </div>
      )}
    </Dialog>
  );
}
