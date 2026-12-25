"use client";

import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { LoadError } from "@/components/data";
import { Button, Dialog, Input, Skeleton } from "@/components/ui";
import {
  scheduleQueryKeys,
  SLOT_LABEL,
  type ScheduleCandidate,
  type SlotName,
} from "@/features/schedule/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import styles from "./schedule.module.css";

/** ADM-05 AC-01: bấm dấu + ở ô trống thì chọn nhiệm vụ đúng độ khó, thay cho kéo thả. */
export function MissionPickerDialog({
  seasonId,
  cityId,
  weekNo,
  slot,
  placed,
  onPick,
  onClose,
}: {
  seasonId: number;
  cityId: number;
  weekNo: number;
  slot: SlotName;
  /** Nhiệm vụ đã nằm trong lưới (kể cả chưa lưu): không chọn lại được (BR-04). */
  placed: Map<number, number>;
  onPick: (mission: ScheduleCandidate) => void;
  onClose: () => void;
}) {
  const [keyword, setKeyword] = useState("");
  const candidates = useQuery({
    queryKey: [...scheduleQueryKeys.missions(seasonId, cityId), keyword, slot],
    staleTime: 0,
    queryFn: () =>
      unwrap(
        api.GET("/admin/schedule/missions", {
          params: { query: { seasonId, cityId, q: keyword || undefined, difficulty: slot } },
        }),
      ),
  });
  const free = candidates.data?.filter((c) => !placed.has(c.id));

  return (
    <Dialog
      open
      size="md"
      onOpenChange={(o) => !o && onClose()}
      title={`Chọn nhiệm vụ ${SLOT_LABEL[slot]} – Tuần ${weekNo}`}
      actions={
        <Button variant="secondary" onClick={onClose}>
          Đóng
        </Button>
      }
    >
      <div className={styles.picker}>
        <Input
          label="Tìm"
          placeholder="Tên hoặc mã"
          value={keyword}
          onChange={(e) => setKeyword(e.target.value)}
        />
        {candidates.isLoading && <Skeleton height={64} radius="var(--radius-md)" />}
        {candidates.isError && !candidates.data && (
          <LoadError
            message={errorMessageOf(candidates.error)}
            onRetry={() => void candidates.refetch()}
          />
        )}
        {free?.length === 0 && (
          <p className={styles.pickerEmpty}>
            Không còn nhiệm vụ {SLOT_LABEL[slot]} nào chưa xếp. Tạo thêm ở Kho nhiệm vụ.
          </p>
        )}
        <ul className={styles.list}>
          {free?.map((c) => (
            <li key={c.id}>
              <button type="button" className={styles.pick} onClick={() => onPick(c)}>
                <span className={styles.itemMeta}>{c.code}</span>
                <span className={styles.itemTitle}>{c.title}</span>
                {c.address && <span className={styles.itemAddress}>{c.address}</span>}
              </button>
            </li>
          ))}
        </ul>
      </div>
    </Dialog>
  );
}
