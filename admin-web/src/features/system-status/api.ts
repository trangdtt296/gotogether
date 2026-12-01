"use client";

import { useQuery } from "@tanstack/react-query";
import { api, unwrap } from "@/lib/api/client";

export const healthKeys = { all: ["health"] as const };

/** GET /public/health – kiểm tra backend. */
export function useHealth() {
  return useQuery({
    queryKey: healthKeys.all,
    queryFn: () => unwrap(api.GET("/public/health")),
    // Chỉ để hiện trạng thái kết nối, không bật banner lỗi chung
    meta: { silentError: true },
  });
}
