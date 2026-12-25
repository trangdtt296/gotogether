"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { LoadError } from "@/components/data";
import { Button, Card, ConfirmDialog, Skeleton, toast } from "@/components/ui";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { cleanConfirm, cleanedToast } from "@/features/operations/messages";
import { operationsQueryKeys, totalOf, type DueData } from "@/features/operations/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import styles from "./operations.module.css";

const ROWS: { key: keyof Omit<DueData, "lastRunAt">; label: string }[] = [
  { key: "accounts", label: "Tài khoản đã chờ xóa đủ 30 ngày" },
  { key: "logs", label: "Nhật ký đăng nhập, mã OTP, phiên xác thực quá hạn" },
  { key: "checkinLocations", label: "Tọa độ check-in quá thời hạn lưu" },
  { key: "notifications", label: "Thông báo cũ hơn 90 ngày" },
];

/**
 * ADM-22 luồng chính bước 4, AC-02, BR-06, BR-07 (QĐ-82): admin dọn dữ liệu đến hạn bằng tay, ít
 * nhất mỗi tuần. Số lượng tính lúc mở khối.
 */
export function DueDataPanel() {
  const queryClient = useQueryClient();
  const [confirming, setConfirming] = useState(false);
  const due = useQuery({
    queryKey: operationsQueryKeys.dueData,
    queryFn: () => unwrap(api.GET("/admin/due-data")),
  });
  const clean = useMutation({
    mutationFn: () => unwrap(api.POST("/admin/due-data/clean")),
    onSuccess: (done) => toast({ tone: "success", title: cleanedToast(done) }),
    onError: (error) => {
      if (isBusinessError(error)) toast({ tone: "danger", title: errorMessageOf(error) });
    },
    onSettled: () => {
      setConfirming(false);
      void queryClient.invalidateQueries({ queryKey: operationsQueryKeys.dueData });
      void queryClient.invalidateQueries({ queryKey: operationsQueryKeys.todo });
    },
  });

  if (due.error && !due.data) {
    return <LoadError message={errorMessageOf(due.error)} onRetry={() => void due.refetch()} />;
  }
  if (!due.data) return <Skeleton width="100%" height={240} />;

  const data = due.data;
  const nothing = totalOf(data) === 0;
  const dialog = cleanConfirm(data);
  return (
    <Card className={styles.panel}>
      <div className={styles.head}>
        <div>
          <h2 className={styles.title}>Dọn dữ liệu đến hạn</h2>
          <p className={styles.muted}>
            Xóa vĩnh viễn tài khoản quá hạn xóa và dữ liệu quá thời hạn lưu. Chạy ít nhất 1 lần mỗi
            tuần.
          </p>
        </div>
        <Button
          variant="destructive"
          disabled={nothing || clean.isPending}
          onClick={() => setConfirming(true)}
        >
          Dọn dữ liệu
        </Button>
      </div>
      <dl className={styles.counts}>
        {ROWS.map((r) => (
          <div key={r.key}>
            <dt>{r.label}</dt>
            <dd>{data[r.key].toLocaleString("vi-VN")}</dd>
          </div>
        ))}
      </dl>
      <p className={styles.muted}>
        {nothing ? "Không có dữ liệu đến hạn. " : ""}
        Lần dọn gần nhất: {data.lastRunAt ? formatVnDateTime(data.lastRunAt) : "chưa dọn lần nào"}
      </p>
      {confirming && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !clean.isPending && setConfirming(false)}
          title={dialog.title}
          description={dialog.body}
          cancelLabel={dialog.cancel}
          confirmLabel={dialog.confirm}
          loading={clean.isPending}
          onConfirm={() => clean.mutate()}
        />
      )}
    </Card>
  );
}
