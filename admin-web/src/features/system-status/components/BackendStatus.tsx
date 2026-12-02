"use client";

import { Badge } from "@/components/ui";
import { useHealth } from "@/features/system-status/api";

/** Hiện trạng thái kết nối backend (dùng ở trang đăng nhập khi dev). */
export function BackendStatus() {
  const { data, isLoading, isError } = useHealth();
  if (isLoading)
    return (
      <Badge tone="neutral" icon="clock">
        Đang kiểm tra máy chủ…
      </Badge>
    );
  if (isError || !data) return <Badge tone="danger">Không kết nối được máy chủ</Badge>;
  return (
    <Badge tone="success">
      Backend {data.status} · {data.env} · v{data.version}
    </Badge>
  );
}
