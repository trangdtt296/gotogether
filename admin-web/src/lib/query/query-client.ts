import { MutationCache, QueryCache, QueryClient } from "@tanstack/react-query";
import { ApiError, NetworkError } from "@/lib/http";

/** `meta` khai báo trên query / mutation. */
export interface AppQueryMeta extends Record<string, unknown> {
  /** Không bật banner / chuyển trang chung khi lỗi (màn hình tự hiện lỗi). */
  silentError?: boolean;
}

declare module "@tanstack/react-query" {
  interface Register {
    queryMeta: AppQueryMeta;
    mutationMeta: AppQueryMeta;
  }
}

export interface GlobalErrorHandlers {
  /** Phiên hết hạn / chưa đăng nhập (401): về trang đăng nhập ADM-01. */
  onUnauthorized: () => void;
  /** Không kết nối được máy chủ: banner "Mất kết nối" đầu trang. */
  onNetworkError: () => void;
}

/**
 * Lỗi 4xx là lỗi nghiệp vụ (MSG của SRS) nên không gọi lại; mất mạng cũng không tự gọi lại mà để
 * người dùng bấm "Thử lại" trên banner. Chỉ lỗi máy chủ 5xx được thử lại 1 lần.
 */
export function shouldRetry(failureCount: number, error: unknown): boolean {
  if (error instanceof NetworkError) return false;
  if (error instanceof ApiError && error.status < 500) return false;
  return failureCount < 1;
}

export function createQueryClient(handlers: GlobalErrorHandlers): QueryClient {
  const onError = (error: unknown, meta: AppQueryMeta | undefined) => {
    if (meta?.silentError) return;
    if (error instanceof ApiError && error.status === 401) handlers.onUnauthorized();
    else if (error instanceof NetworkError) handlers.onNetworkError();
  };
  return new QueryClient({
    queryCache: new QueryCache({ onError: (error, query) => onError(error, query.meta) }),
    mutationCache: new MutationCache({
      onError: (error, _vars, _ctx, mutation) => onError(error, mutation.meta),
    }),
    defaultOptions: {
      queries: { staleTime: 30_000, retry: shouldRetry },
      mutations: { retry: false },
    },
  });
}
