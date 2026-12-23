"use client";

import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Badge, Banner, Button, Card, Icon, Skeleton, toast } from "@/components/ui";
import { formatVnDate, formatVnDateTime } from "@/features/legal/effective-time";
import {
  GENDER_LABEL,
  LOGIN_METHOD_LABEL,
  USER_STATUS,
  userQueryKeys,
  type UserDetail,
} from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { useSession } from "@/lib/auth/session-context";
import { errorMessageOf } from "@/lib/http";
import { BirthDateDialog } from "./BirthDateDialog";
import { LockDialog } from "./LockDialog";
import { UserHistory } from "./UserHistory";
import styles from "./users.module.css";

/** `YYYY-MM-DD` → `dd/MM/yyyy`. */
const isoToVn = (date: string) => date.split("-").reverse().join("/");

/** ADM-16 luồng chính 2–5: hồ sơ bên trái, các tab lịch sử bên phải. */
export function UserProfile({ id }: { id: number }) {
  const queryClient = useQueryClient();
  const isAdmin = useSession().role === "ADMIN";
  const [dialog, setDialog] = useState<"lock" | "birthDate">();
  const query = useQuery({
    queryKey: userQueryKeys.detail(id),
    queryFn: () => unwrap(api.GET("/admin/users/{userId}", { params: { path: { userId: id } } })),
    staleTime: 0,
  });

  const u = query.data;
  if (!u) {
    return (
      <Card>
        {query.error ? (
          <Banner
            tone="danger"
            action={
              <Button variant="secondary" onClick={() => void query.refetch()}>
                Thử lại
              </Button>
            }
          >
            {errorMessageOf(query.error)}
          </Banner>
        ) : (
          <Skeleton height="320px" />
        )}
      </Card>
    );
  }

  const done = (next: UserDetail, message: string) => {
    setDialog(undefined);
    queryClient.setQueryData(userQueryKeys.detail(id), next);
    // Kết quả tìm và tab Vi phạm đổi theo
    void queryClient.invalidateQueries({ queryKey: userQueryKeys.all });
    toast({ tone: "success", title: message });
  };
  const status = USER_STATUS[u.status];
  // BR-04: chờ xóa chỉ xem
  const editable = u.status !== "PENDING_DELETION";

  return (
    <div className={styles.layout}>
      <Card>
        <div className={styles.stack}>
          <div className={styles.identity}>
            {u.avatarUrl ? (
              // eslint-disable-next-line @next/next/no-img-element -- ảnh ở kho ảnh hoặc Google
              <img className={styles.avatar} src={u.avatarUrl} alt="" />
            ) : (
              <span className={styles.avatar}>
                <Icon name="profile" size={24} />
              </span>
            )}
            <div>
              <h2>{u.displayName ?? "Chưa đặt tên"}</h2>
              <span className={styles.sub}>
                {u.username ? `@${u.username} · ` : ""}
                {u.code}
              </span>
            </div>
          </div>
          <div>
            <Badge tone={status.tone}>{status.label}</Badge>
          </div>
          {u.status === "PENDING_DELETION" && (
            <Banner tone="warning">
              Tài khoản đang chờ xóa, chỉ xem được.
              {u.purgeAfter && ` Xóa vĩnh viễn ngày ${formatVnDate(u.purgeAfter)}.`}
            </Banner>
          )}
          {u.status === "LOCKED" && u.lockReason && (
            <Banner tone="danger">
              {u.lockedAt && `Khóa lúc ${formatVnDateTime(u.lockedAt)}. `}Lý do: {u.lockReason}
            </Banner>
          )}
          <dl className={styles.details}>
            <dt>Email</dt>
            <dd>{u.email ?? "—"}</dd>
            <dt>Đăng nhập</dt>
            <dd>{u.loginMethods.map((m) => LOGIN_METHOD_LABEL[m]).join(", ") || "—"}</dd>
            <dt>Thành phố</dt>
            <dd>{u.mainCityName ?? "—"}</dd>
            {/* BR-03 */}
            <dt>{u.birthDate ? "Ngày sinh" : "Năm sinh"}</dt>
            <dd>{u.birthDate ? isoToVn(u.birthDate) : (u.birthYear ?? "—")}</dd>
            <dt>Giới tính</dt>
            <dd>{u.gender ? GENDER_LABEL[u.gender] : "—"}</dd>
            <dt>Tham gia</dt>
            <dd>{formatVnDate(u.joinedAt)}</dd>
          </dl>
          {editable && (
            <div className={styles.actions}>
              {u.status === "LOCKED" ? (
                <Button onClick={() => setDialog("lock")}>Mở khóa</Button>
              ) : (
                <Button variant="destructive" onClick={() => setDialog("lock")}>
                  Khóa tài khoản
                </Button>
              )}
              {isAdmin && u.birthYear && (
                <Button variant="secondary" onClick={() => setDialog("birthDate")}>
                  Sửa ngày sinh
                </Button>
              )}
            </div>
          )}
        </div>
      </Card>

      <UserHistory id={id} />

      {dialog === "lock" && (
        <LockDialog
          user={u}
          onClose={() => setDialog(undefined)}
          onDone={(next) =>
            done(next, next.status === "LOCKED" ? "Đã khóa tài khoản." : "Đã mở khóa tài khoản.")
          }
        />
      )}
      {dialog === "birthDate" && (
        <BirthDateDialog
          user={u}
          onClose={() => setDialog(undefined)}
          onDone={(next) => done(next, "Đã sửa ngày sinh.")}
        />
      )}
    </div>
  );
}
