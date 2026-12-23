"use client";

import { useMutation, useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Banner, Button, Dialog, Input, Select, Skeleton } from "@/components/ui";
import { formatVnDate } from "@/features/legal/effective-time";
import { categoryLabel } from "@/features/moderation/labels";
import { userQueryKeys, type UserDetail } from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { ApiError, errorMessageOf } from "@/lib/http";
import { ActionError } from "./ActionError";
import styles from "./users.module.css";

const REPORT_LIMIT = 100;

/** A2: sửa ngày sinh theo một báo cáo APP-43 người này đã gửi; tuổi do máy chủ kiểm tra (V-02). */
export function BirthDateDialog({
  user,
  onClose,
  onDone,
}: {
  user: UserDetail;
  onClose: () => void;
  onDone: (user: UserDetail) => void;
}) {
  const [birthDate, setBirthDate] = useState(user.birthDate ?? "");
  const [reportId, setReportId] = useState("");
  const params = { path: { userId: user.id } };
  const reports = useQuery({
    queryKey: [...userQueryKeys.detail(user.id), "report-options"],
    queryFn: () =>
      unwrap(
        api.GET("/admin/users/{userId}/reports", {
          params: { ...params, query: { page: 1, size: REPORT_LIMIT } },
        }),
      ),
    staleTime: 0,
  });
  const save = useMutation({
    mutationFn: () =>
      unwrap(
        api.PUT("/admin/users/{userId}/birth-date", {
          params,
          body: { birthDate, reportId: Number(reportId) },
        }),
      ),
    onSuccess: onDone,
  });
  const dateError =
    save.error instanceof ApiError && save.error.status === 400 ? save.error : undefined;
  const none = reports.data?.totalItems === 0;

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      dismissible={false}
      title="Sửa ngày sinh"
      description="Chỉ sửa khi đã xác minh yêu cầu người dùng gửi từ app."
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Hủy
          </Button>
          <Button
            onClick={() => save.mutate()}
            loading={save.isPending}
            disabled={!birthDate || !reportId || birthDate === user.birthDate}
          >
            Lưu
          </Button>
        </>
      }
    >
      <div className={styles.stack}>
        {!dateError && <ActionError error={save.error} onRetry={() => save.mutate()} />}
        {reports.isLoading && <Skeleton height="80px" />}
        {reports.error && (
          <Banner
            tone="danger"
            action={
              <Button variant="secondary" onClick={() => void reports.refetch()}>
                Thử lại
              </Button>
            }
          >
            {errorMessageOf(reports.error)}
          </Banner>
        )}
        {none && (
          <Banner tone="warning">
            Người dùng chưa gửi báo cáo nào từ app nên chưa sửa được ngày sinh.
          </Banner>
        )}
        {!!reports.data?.totalItems && (
          <>
            <Select
              id="birth-date-report"
              label="Báo cáo yêu cầu sửa"
              required
              placeholder="Chọn báo cáo"
              options={reports.data.items.map((r) => ({
                value: String(r.reportId),
                label: `#${r.reportId} · ${formatVnDate(r.sentAt)} · ${categoryLabel(r.category)}`,
              }))}
              value={reportId}
              onValueChange={setReportId}
              hint={reports.data.items.find((r) => String(r.reportId) === reportId)?.description}
            />
            <Input
              name="birthDate"
              type="date"
              label="Ngày sinh mới"
              required
              value={birthDate}
              error={dateError?.displayMessage}
              onChange={(e) => {
                setBirthDate(e.target.value);
                save.reset();
              }}
            />
          </>
        )}
      </div>
    </Dialog>
  );
}
