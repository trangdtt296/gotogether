"use client";

import { useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { Card, Icon } from "@/components/ui";
import { DUE_DATA_HREF, operationsQueryKeys } from "@/features/operations/types";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import styles from "./operations.module.css";

/**
 * ADM-02 BR-06, AC-04 (QĐ-82): ô “Việc cần làm” cho vai trò Quản trị (người vào được ADM-19, ADM-22).
 * Không có việc thì ẩn.
 */
export function AdminTodoCard() {
  const allowed = useCan("ADM-22");
  const todo = useQuery({
    queryKey: operationsQueryKeys.todo,
    queryFn: () => unwrap(api.GET("/admin/dashboard/todo")),
    enabled: allowed,
  });
  const data = todo.data;
  if (!allowed || !data) return null;

  const items = [
    data.seasonsToFinalize > 0 && {
      href: "/seasons",
      label: `${data.seasonsToFinalize} mùa chờ chốt`,
    },
    data.accountsDue > 0 && {
      href: DUE_DATA_HREF,
      label: `${data.accountsDue} tài khoản quá hạn xóa`,
    },
    data.dataDue && { href: DUE_DATA_HREF, label: "Có dữ liệu quá thời hạn lưu" },
  ].filter((i): i is { href: string; label: string } => Boolean(i));
  if (items.length === 0) return null;

  return (
    <Card className={styles.todo} aria-labelledby="admin-todo-title">
      <h2 id="admin-todo-title" className={styles.title}>
        Việc cần làm
      </h2>
      <ul className={styles.todoList}>
        {items.map((i) => (
          <li key={i.label}>
            <Link href={i.href} className={styles.todoLink}>
              <Icon name="warning" size={16} />
              {i.label}
            </Link>
          </li>
        ))}
      </ul>
    </Card>
  );
}
