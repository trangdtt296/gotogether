import { MutationCache, QueryCache, QueryClient } from "@tanstack/react-query";
import { ApiError, NetworkError } from "@/lib/http";
import { COMMON_MSG, fillMsgParams, requireMsg } from "@/lib/messages";

/** `meta` khai báo trên query / mutation. */
export interface AppQueryMeta extends Record<string, unknown> {
  /** Không bật banner / toast / chuyển trang chung khi lỗi (màn hình tự hiện lỗi). */
  silentError?: boolean;
}

declare module "@tanstack/react-query" {
  interface Register {
    queryMeta: AppQueryMeta;
    mutationMeta: AppQueryMeta;
  }
}

/** Thông báo lỗi chung (app hiện bằng toast đỏ). */
export interface ErrorNotice {
  title: string;
  description?: string;
}

export interface GlobalErrorHandlers {
  /** Phiên hết hạn / chưa đăng nhập (401): về trang đăng nhập ADM-01. */
  onUnauthorized: () => void;
  /** Không kết nối được máy chủ: banner "Mất kết nối" đầu trang. */
  onNetworkError: () => void;
  /** 403 (vd vai trò bị đổi giữa phiên) và lỗi máy chủ khi gửi dữ liệu: toast đỏ. */
  onErrorNotice: (notice: ErrorNotice) => void;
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

/** Nội dung toast cho lỗi có MSG riêng; không có thì dùng `fallback` (MSG chung). */
function noticeOf(error: ApiError, fallback?: string): ErrorNotice {
  const msg = error.msg ?? (fallback ? requireMsg(fallback) : undefined);
  if (!msg) return { title: error.displayMessage ?? error.message };
  const body = fillMsgParams(msg.body, error.params);
  return msg.title ? { title: msg.title, description: body } : { title: body };
}

/**
 * Lỗi được xử lý chung (màn hình không phải làm gì):
 * - 401 → trang đăng nhập; mất mạng → banner "Mất kết nối";
 * - 403 → toast nội dung backend trả ("Bạn không có quyền…");
 * - 5xx của mutation → toast "Hệ thống đang bận" (MSG-A01-06). 5xx của query do màn hình hiện tại
 *   chỗ (vd trạng thái lỗi của DataTable) nên không toast, tránh báo 2 lần.
 * Lỗi 4xx khác là lỗi nghiệp vụ: màn hình tự hiện (form dùng `applyApiErrorToForm`).
 */
export function createQueryClient(handlers: GlobalErrorHandlers): QueryClient {
  const onError = (error: unknown, meta: AppQueryMeta | undefined, isMutation: boolean) => {
    if (meta?.silentError) return;
    if (error instanceof NetworkError) handlers.onNetworkError();
    if (!(error instanceof ApiError)) return;
    if (error.status === 401) handlers.onUnauthorized();
    else if (error.status === 403) handlers.onErrorNotice(noticeOf(error));
    else if (error.status >= 500 && isMutation) {
      handlers.onErrorNotice(noticeOf(error, COMMON_MSG.serverBusy));
    }
  };
  return new QueryClient({
    queryCache: new QueryCache({ onError: (error, query) => onError(error, query.meta, false) }),
    mutationCache: new MutationCache({
      onError: (error, _vars, _ctx, mutation) => onError(error, mutation.meta, true),
    }),
    defaultOptions: {
      queries: { staleTime: 30_000, retry: shouldRetry },
      mutations: { retry: false },
    },
  });
}
