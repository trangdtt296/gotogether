"use client";

import { QueryClientProvider, type QueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { connectionToast } from "@/components/feedback";
import { toast, ToastProvider, TooltipProvider } from "@/components/ui";
import { createQueryClient } from "@/lib/query/query-client";

export function Providers({ children }: { children: React.ReactNode }) {
  const [client] = useState(() => {
    const retry = () =>
      void queryClient.refetchQueries({ predicate: (q) => q.state.status === "error" });
    const queryClient: QueryClient = createQueryClient({
      onUnauthorized: () => {
        // Phiên hết hạn: về ADM-01, giữ trang đang mở để đăng nhập xong quay lại
        const { pathname } = window.location;
        if (!pathname.startsWith("/login")) {
          // Cố ý tải lại toàn trang (không dùng router.push) để xóa sạch cache và state của phiên cũ
          // eslint-disable-next-line @next/next/no-location-assign-relative-destination
          window.location.assign(`/login?next=${encodeURIComponent(pathname)}`);
        }
      },
      onNetworkError: () => connectionToast(retry),
      onErrorNotice: (notice) => toast({ tone: "danger", ...notice }),
    });
    return queryClient;
  });

  return (
    <QueryClientProvider client={client}>
      <TooltipProvider delayDuration={300}>
        <ToastProvider>{children}</ToastProvider>
      </TooltipProvider>
    </QueryClientProvider>
  );
}
