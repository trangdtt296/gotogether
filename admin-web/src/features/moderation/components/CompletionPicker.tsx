"use client";

import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Banner, Button, Dialog, Input, Skeleton } from "@/components/ui";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { moderationQueryKeys, type Completion } from "@/features/moderation/labels";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import styles from "./moderation.module.css";

/** ADM-15 A5: tìm lượt hoàn thành theo tên hoặc mã nhóm rồi gắn vào báo cáo. */
export function CompletionPicker({
  onPick,
  onClose,
}: {
  onPick: (completion: Completion) => void;
  onClose: () => void;
}) {
  const [text, setText] = useState("");
  const [keyword, setKeyword] = useState("");
  const results = useQuery({
    queryKey: [...moderationQueryKeys.all, "completions", keyword],
    queryFn: () =>
      unwrap(api.GET("/admin/moderation/completions", { params: { query: { q: keyword } } })),
    enabled: keyword !== "",
    staleTime: 0,
  });

  return (
    <Dialog
      open
      size="lg"
      onOpenChange={(open) => !open && onClose()}
      title="Chọn lượt hoàn thành bị báo cáo"
      description="Tìm nhóm được nhắc tới trong báo cáo, rồi chọn đúng nhiệm vụ và thời điểm."
      actions={
        <Button variant="secondary" onClick={onClose}>
          Đóng
        </Button>
      }
    >
      <form
        className={styles.searchRow}
        onSubmit={(e) => {
          e.preventDefault();
          setKeyword(text.trim());
        }}
      >
        <Input
          name="completion-search"
          label="Tên nhóm hoặc mã nhóm"
          value={text}
          autoComplete="off"
          onChange={(e) => setText(e.target.value)}
        />
        <Button type="submit" icon="search" disabled={!text.trim()}>
          Tìm kiếm
        </Button>
      </form>
      {results.isLoading && <Skeleton height="120px" />}
      {results.error && (
        <Banner
          tone="danger"
          action={
            <Button variant="secondary" onClick={() => void results.refetch()}>
              Thử lại
            </Button>
          }
        >
          {errorMessageOf(results.error)}
        </Banner>
      )}
      {results.data?.length === 0 && (
        <p className={styles.hint}>Không có lượt hoàn thành nào của nhóm “{keyword}”.</p>
      )}
      {!!results.data?.length && (
        <ul className={styles.results}>
          {results.data.map((c) => (
            <li key={c.id}>
              <button type="button" onClick={() => onPick(c)}>
                <strong>{c.missionTitle}</strong>
                <span>
                  {c.groupName} · {c.cityName} · {c.seasonName}
                </span>
                <span>
                  {formatVnDateTime(c.completedAt)} · {c.submittedByName} gửi ảnh
                  {c.status === "CANCELLED" && " · Đã hủy"}
                </span>
              </button>
            </li>
          ))}
        </ul>
      )}
    </Dialog>
  );
}
