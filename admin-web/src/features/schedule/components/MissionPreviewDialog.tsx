"use client";

import { useQuery } from "@tanstack/react-query";
import { useCan } from "@/lib/auth/session-context";
import {
  Badge,
  Banner,
  Button,
  Dialog,
  DifficultyBadge,
  Skeleton,
  type Difficulty,
} from "@/components/ui";
import {
  missionQueryKeys,
  SOURCE_LABEL,
  STATUS,
  TYPE_LABEL,
  type MissionDetail,
} from "@/features/missions/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import type { ScheduleMission } from "@/features/schedule/types";
import styles from "./schedule.module.css";

/**
 * ADM-05 AC-04: bấm ô đã xếp thì xem nhanh nhiệm vụ ngay tại màn Lịch nhiệm vụ (chỉ xem), không
 * rời trang nên không mất thay đổi chưa lưu. "Sửa nhiệm vụ" mở ADM-04 ở tab mới.
 */
export function MissionPreviewDialog({
  mission,
  onClose,
}: {
  mission: ScheduleMission;
  onClose: () => void;
}) {
  const canEdit = useCan("ADM-04");
  const detail = useQuery({
    queryKey: missionQueryKeys.detail(mission.id),
    staleTime: 0,
    queryFn: () =>
      unwrap(api.GET("/admin/missions/{id}", { params: { path: { id: mission.id } } })),
  });
  const m: MissionDetail | undefined = detail.data;

  return (
    <Dialog
      open
      size="md"
      onOpenChange={(o) => !o && onClose()}
      title={`${m?.code ?? mission.code} – ${m?.title ?? mission.title}`}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Đóng
          </Button>
          {canEdit && (
            <Button
              icon="external-link"
              onClick={() => window.open(`/missions/${mission.id}`, "_blank", "noopener")}
            >
              Sửa nhiệm vụ
            </Button>
          )}
        </>
      }
    >
      {detail.isLoading && <Skeleton height={160} radius="var(--radius-md)" />}
      {detail.isError && (
        <Banner
          tone="danger"
          action={
            <Button variant="secondary" size="sm" onClick={() => detail.refetch()}>
              Thử lại
            </Button>
          }
        >
          {errorMessageOf(detail.error)}
        </Banner>
      )}
      {m && (
        <dl className={styles.detail}>
          <dt>Thành phố</dt>
          <dd>{m.cityName}</dd>
          <dt>Độ khó</dt>
          <dd>
            <DifficultyBadge
              difficulty={m.difficulty.toLowerCase() as Difficulty}
              points={`+${mission.points}`}
            />
          </dd>
          <dt>Loại</dt>
          <dd>{TYPE_LABEL[m.type]}</dd>
          <dt>Trạng thái</dt>
          <dd>
            <Badge tone={STATUS[m.status].tone}>{STATUS[m.status].label}</Badge>
          </dd>
          {m.type === "SINGLE_POINT" && (
            <>
              <dt>Địa điểm</dt>
              <dd>{m.address || "Chưa nhập"}</dd>
              <dt>Bán kính</dt>
              <dd>{m.radiusM ? `${m.radiusM} m` : "Chưa nhập"}</dd>
            </>
          )}
          <dt>Nguồn</dt>
          <dd>{m.proposerName ? `Đề xuất của ${m.proposerName}` : SOURCE_LABEL[m.source]}</dd>
          <dt>Mô tả</dt>
          <dd className={styles.detailText}>{m.description}</dd>
        </dl>
      )}
    </Dialog>
  );
}
