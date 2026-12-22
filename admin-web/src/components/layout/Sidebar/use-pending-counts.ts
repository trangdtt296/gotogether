import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { proposalQueryKeys } from "@/features/proposals/status";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";

/**
 * Số việc chờ xử lý cạnh mục menu, theo mã màn hình. Hiện có đề xuất "Đã gửi" (ADM-06).
 *
 * Chỉ tải lại khi chuyển trang, quay lại tab hoặc sau khi ra quyết định. Không hỏi định kỳ: mỗi
 * lệnh gọi được tính là một thao tác, phiên sẽ không còn hết hạn sau 30 phút (ADM-01 BR-05).
 */
export function usePendingCounts(pathname: string): Record<string, number> {
  const canSeeProposals = useCan("ADM-06");
  const proposals = useQuery({
    queryKey: [...proposalQueryKeys.all, "pending-count", pathname],
    queryFn: () =>
      unwrap(
        api.GET("/admin/proposals", {
          params: { query: { status: "SUBMITTED", page: 1, size: 1 } },
        }),
      ),
    enabled: canSeeProposals,
    placeholderData: keepPreviousData,
    refetchOnWindowFocus: true,
    // Không đếm được thì chỉ ẩn số, không báo lỗi trên mọi trang
    meta: { silentError: true },
  });
  return { "ADM-06": proposals.data?.totalItems ?? 0 };
}
