"use client";

import { useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { Icon, Skeleton, type IconName } from "@/components/ui";
import { moderationQueryKeys } from "@/features/moderation/labels";
import { DUE_DATA_HREF, operationsQueryKeys } from "@/features/operations/types";
import { proposalQueryKeys } from "@/features/proposals/status";
import { dataExportQueryKeys } from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import styles from "./operations.module.css";

interface Todo {
  href: string;
  icon: IconName;
  /** null: chỉ biết là có, không đếm. */
  count: number | null;
  label: string;
  reason: string;
  action: string;
}

/**
 * ADM-02 BR-06, AC-04 (QĐ-82): “Việc cần làm” ở đầu Dashboard. Mỗi vai trò chỉ thấy việc ở màn mình
 * vào được; xếp theo mức cần xử lý trước.
 */
export function AdminTodoPanel() {
  const canModerate = useCan("ADM-15");
  const canUsers = useCan("ADM-16");
  const canProposals = useCan("ADM-06");
  const canOperate = useCan("ADM-22");
  const common = { staleTime: 0 };

  const reports = useQuery({
    ...common,
    queryKey: moderationQueryKeys.counts,
    queryFn: () => unwrap(api.GET("/admin/moderation/pending-counts")),
    enabled: canModerate,
  });
  const exportRequests = useQuery({
    ...common,
    queryKey: [...dataExportQueryKeys.all, "count"],
    queryFn: () =>
      unwrap(
        api.GET("/admin/data-export-requests", {
          params: { query: { pendingOnly: true, page: 1, size: 1 } },
        }),
      ),
    enabled: canUsers,
  });
  const operations = useQuery({
    ...common,
    queryKey: operationsQueryKeys.todo,
    queryFn: () => unwrap(api.GET("/admin/dashboard/todo")),
    enabled: canOperate,
  });
  const proposals = useQuery({
    ...common,
    queryKey: [...proposalQueryKeys.all, "pending-count"],
    queryFn: () =>
      unwrap(
        api.GET("/admin/proposals", {
          params: { query: { status: "SUBMITTED", page: 1, size: 1 } },
        }),
      ),
    enabled: canProposals,
  });

  const queries = [reports, exportRequests, operations, proposals];
  if (queries.some((q) => q.isLoading)) return <Skeleton height={120} />;
  const failed = queries.filter((q) => q.isError);

  const all: Todo[] = [
    {
      href: "/moderation",
      icon: "flag",
      count: reports.data?.userReports ?? 0,
      label: "báo cáo chờ xử lý",
      reason: "Người chơi báo nội dung hoặc tài khoản vi phạm",
      action: "Xử lý",
    },
    {
      href: "/moderation?queue=PHOTO_REMOVAL",
      icon: "eye-off",
      count: reports.data?.photoRemovals ?? 0,
      label: "yêu cầu gỡ ảnh",
      reason: "Có người muốn gỡ ảnh có mặt mình",
      action: "Xử lý",
    },
    {
      href: "/users?tab=data-requests",
      icon: "mail",
      count: exportRequests.data?.totalItems ?? 0,
      label: "yêu cầu bản sao dữ liệu",
      reason: "Phải gửi trước hạn của từng yêu cầu",
      action: "Gửi tệp",
    },
    {
      href: "/seasons",
      icon: "leaderboard",
      count: operations.data?.seasonsToFinalize ?? 0,
      label: "mùa chờ chốt",
      reason: "Mùa đã kết thúc, chưa chốt bảng xếp hạng",
      action: "Chốt mùa",
    },
    {
      href: DUE_DATA_HREF,
      icon: "profile",
      count: operations.data?.accountsDue ?? 0,
      label: "tài khoản quá hạn xóa",
      reason: "Đã hết thời gian chờ xóa",
      action: "Dọn dữ liệu",
    },
    {
      href: "/proposals",
      icon: "star",
      count: proposals.data?.totalItems ?? 0,
      label: "đề xuất chờ duyệt",
      reason: "Người gửi đang chờ kết quả",
      action: "Duyệt",
    },
    {
      href: DUE_DATA_HREF,
      icon: "trash",
      count: operations.data?.dataDue ? null : 0,
      label: "Có dữ liệu quá thời hạn lưu",
      reason: "Cần dọn theo thời hạn đã đặt",
      action: "Dọn dữ liệu",
    },
  ];
  const items = all.filter((i) => i.count !== 0);

  const recount = failed.length > 0 && (
    <p className={styles.todoFailed}>
      {items.length > 0 ? "Chưa đếm được hết các việc." : "Chưa đếm được việc cần làm."}
      <button type="button" onClick={() => failed.forEach((q) => void q.refetch())}>
        Đếm lại
      </button>
    </p>
  );
  // Chưa biết có việc hay không thì không hiện khối cảnh báo
  if (items.length === 0 && recount) return recount;
  if (items.length === 0) {
    return (
      <p className={styles.todoClear}>
        <Icon name="check" size={20} />
        Không có việc nào cần xử lý
      </p>
    );
  }

  return (
    <section className={styles.todo} aria-labelledby="admin-todo-title">
      <h2 id="admin-todo-title" className={styles.todoTitle}>
        <Icon name="warning" size={20} />
        Việc cần làm
      </h2>
      {items.length > 0 && (
        <ul className={styles.todoList}>
          {items.map((i) => (
            <li key={i.label}>
              <Link href={i.href} className={styles.todoItem}>
                <span className={styles.todoIcon} aria-hidden>
                  <Icon name={i.icon} size={20} />
                </span>
                <span className={styles.todoText}>
                  <strong>
                    {i.count !== null && (
                      <>
                        <span className={styles.todoCount}>
                          {i.count.toLocaleString("vi-VN")}
                        </span>{" "}
                      </>
                    )}
                    {i.label}
                  </strong>
                  <span>{i.reason}</span>
                </span>
                <span className={styles.todoAction}>
                  {i.action}
                  <Icon name="chevron-right" size={16} />
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
      {recount}
    </section>
  );
}
