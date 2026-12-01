"use client";

import { useQuery } from "@tanstack/react-query";
import { apiFetch } from "@/lib/http";

export interface HealthResponse {
  status: string;
  env: string;
  version: string;
  serverTime: string;
  gameTimeZone: string;
}

export const healthKeys = { all: ["health"] as const };

/** GET /public/health – kiểm tra backend. */
export function useHealth() {
  return useQuery({
    queryKey: healthKeys.all,
    queryFn: () => apiFetch<HealthResponse>("/public/health"),
    retry: false,
  });
}
