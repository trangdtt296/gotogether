"use client";

import { StatusPill } from "@/components/ui";
import { useHealth } from "@/features/system-status/api";

/** Hiện trạng thái kết nối backend (dùng ở trang đăng nhập khi dev). */
export function BackendStatus() {
  const { data, isLoading, isError } = useHealth();
  if (isLoading) return <StatusPill tone="gray">Đang kiểm tra máy chủ…</StatusPill>;
  if (isError || !data) return <StatusPill tone="red">Không kết nối được máy chủ</StatusPill>;
  return (
    <StatusPill tone="green">
      Backend {data.status} · {data.env} · v{data.version}
    </StatusPill>
  );
}
