"use client";

import { QueryClientProvider } from "@tanstack/react-query";
import { useState } from "react";
import { NetworkBanner } from "@/components/feedback/NetworkBanner/NetworkBanner";
import { toast, ToastProvider, TooltipProvider } from "@/components/ui";
import { createQueryClient } from "@/lib/query/query-client";

export function Providers({ children }: { children: React.ReactNode }) {
  const [offline, setOffline] = useState(false);
  const [client] = useState(() =>
    createQueryClient({
      onUnauthorized: () => {
        // Phiên hết hạn: về ADM-01, giữ trang đang mở để đăng nhập xong quay lại
        const { pathname } = window.location;
        if (!pathname.startsWith("/login")) {
          // Cố ý tải lại toàn trang (không dùng router.push) để xóa sạch cache và state của phiên cũ
          // eslint-disable-next-line @next/next/no-location-assign-relative-destination
          window.location.assign(`/login?next=${encodeURIComponent(pathname)}`);
        }
      },
      onNetworkError: () => setOffline(true),
      onErrorNotice: (notice) => toast({ tone: "danger", ...notice }),
    }),
  );

  const retry = () => {
    setOffline(false);
    void client.refetchQueries({ predicate: (q) => q.state.status === "error" });
  };

  return (
    <QueryClientProvider client={client}>
      <TooltipProvider delayDuration={300}>
        <ToastProvider>
          {offline ? <NetworkBanner onRetry={retry} /> : null}
          {children}
        </ToastProvider>
      </TooltipProvider>
    </QueryClientProvider>
  );
}
