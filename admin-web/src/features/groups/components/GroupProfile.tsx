"use client";

import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Badge, Banner, Button, Card, Icon, Skeleton, toast } from "@/components/ui";
import { GROUP_STATUS, groupQueryKeys, type GroupDetail } from "@/features/groups/labels";
import { formatVnDate } from "@/features/legal/effective-time";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { GroupActionDialog, type GroupAction } from "./GroupActionDialog";
import { GroupTabs } from "./GroupTabs";
import styles from "./groups.module.css";

/** ADM-17 luồng chính 2: thông tin nhóm bên trái, các tab bên phải. */
export function GroupProfile({ id }: { id: number }) {
  const queryClient = useQueryClient();
  const [action, setAction] = useState<GroupAction>();
  const query = useQuery({
    queryKey: groupQueryKeys.detail(id),
    queryFn: () =>
      unwrap(api.GET("/admin/groups/{groupId}", { params: { path: { groupId: id } } })),
    staleTime: 0,
  });

  const g = query.data;
  if (!g) {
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

  const done = (next: GroupDetail) => {
    setAction(undefined);
    queryClient.setQueryData(groupQueryKeys.detail(id), next);
    void queryClient.invalidateQueries({ queryKey: groupQueryKeys.all });
    toast({
      tone: "success",
      title: action === "rename" ? "Đã đặt lại tên nhóm." : "Đã ẩn ảnh nhóm.",
    });
  };
  const status = GROUP_STATUS[g.status];
  const active = g.status === "ACTIVE";

  return (
    <div className={styles.layout}>
      <Card>
        <div className={styles.stack}>
          <div className={styles.identity}>
            {g.avatarUrl ? (
              // eslint-disable-next-line @next/next/no-img-element -- ảnh ở kho ảnh
              <img className={styles.avatar} src={g.avatarUrl} alt="Ảnh nhóm" />
            ) : (
              <span className={styles.avatar}>
                <Icon name="group" size={24} />
              </span>
            )}
            <div>
              <h2>{g.name}</h2>
              <span className={styles.sub}>
                Mã {g.inviteCode} · {g.cityName}
              </span>
            </div>
          </div>
          <div>
            <Badge tone={status.tone}>{status.label}</Badge>{" "}
            {g.avatarHidden && <Badge tone="warning">Ảnh đã bị ẩn</Badge>}
          </div>
          <dl className={styles.details}>
            <dt>Ngày tạo</dt>
            <dd>{formatVnDate(g.createdAt)}</dd>
            {g.dissolvedAt && (
              <>
                <dt>Giải tán</dt>
                <dd>{formatVnDate(g.dissolvedAt)}</dd>
              </>
            )}
            <dt>Thành viên</dt>
            <dd>
              {/* BR-01 */}
              {active
                ? `${g.members.length} / ${g.maxMembers}`
                : `${g.members.length} khi giải tán`}
            </dd>
            {active && (
              <>
                <dt>Chờ duyệt</dt>
                <dd>{g.pendingRequestCount} yêu cầu</dd>
                <dt>Điểm mùa</dt>
                <dd>
                  {g.seasonPoints} · {g.seasonRank ? `hạng ${g.seasonRank}` : "chưa xếp hạng"}
                </dd>
              </>
            )}
            <dt>Hoàn thành</dt>
            <dd>{g.completionCount} lượt</dd>
            <dt>Tem đã trao</dt>
            <dd>{g.stampCount}</dd>
            {/* BR-02 */}
            {g.finalRanks.length > 0 && (
              <>
                <dt>Mùa đã chốt</dt>
                <dd>
                  <ul className={styles.ranks}>
                    {g.finalRanks.map((r) => (
                      <li key={r.seasonId}>
                        {r.seasonName}: hạng {r.rank} · {r.points} điểm
                        {r.groupName !== g.name && (
                          <span className={styles.sub}>Tên lúc chốt: {r.groupName}</span>
                        )}
                      </li>
                    ))}
                  </ul>
                </dd>
              </>
            )}
          </dl>
          {/* AC-01, BR-02: nhóm đã giải tán chỉ xem */}
          {active && (
            <div className={styles.actions}>
              <Button variant="secondary" onClick={() => setAction("rename")}>
                Đặt lại tên
              </Button>
              {g.avatarUrl && (
                <Button variant="destructive" onClick={() => setAction("hideAvatar")}>
                  Ẩn ảnh nhóm
                </Button>
              )}
            </div>
          )}
        </div>
      </Card>

      <GroupTabs group={g} />

      {action && (
        <GroupActionDialog
          group={g}
          action={action}
          onClose={() => setAction(undefined)}
          onDone={done}
        />
      )}
    </div>
  );
}
