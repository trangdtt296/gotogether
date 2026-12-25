import { MutationCache, QueryCache, QueryClient } from "@tanstack/react-query";
import { ApiError, NetworkError } from "@/lib/http";
import { COMMON_MSG, fillMsgParams, requireMsg } from "@/lib/messages";

/** `meta` khai báo trên query / mutation. */
export interface AppQueryMeta extends Record<string, unknown> {
  /** Không bật toast / chuyển trang chung khi lỗi (màn hình tự hiện lỗi). */
  silentError?: boolean;
  /** Chỉ bật toast chung khi mất mạng / máy chủ lỗi; lỗi khác màn hình tự hiện (vd ADM-24). */
  connectionErrorOnly?: boolean;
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
  /** Mất mạng hoặc máy chủ lỗi, khi tải lẫn khi gửi: toast đỏ có nút "Thử lại" gọi `retry`. */
  onConnectionError: (notice: ErrorNotice, retry: () => void) => void;
  /** Toast "Thử lại" không còn đúng: đã gửi thao tác khác, hoặc đã đóng form vừa lỗi. */
  onRetryObsolete: () => void;
  /** Chờ máy chủ chạy lại sau 502 / 503 / 504; `true` khi đã chạy. */
  waitForServer: () => Promise<boolean>;
  /** 403 (vd vai trò bị đổi giữa phiên): toast đỏ. */
  onErrorNotice: (notice: ErrorNotice) => void;
}

/**
 * Lỗi 4xx là lỗi nghiệp vụ (MSG của SRS) nên không gọi lại; mất mạng cũng không tự gọi lại mà để
 * người dùng bấm "Thử lại" trên toast. Chỉ lỗi máy chủ 5xx được thử lại 1 lần.
 */
export function shouldRetry(failureCount: number, error: unknown): boolean {
  if (error instanceof NetworkError) return false;
  if (error instanceof ApiError && error.status < 500) return false;
  return failureCount < 1;
}

function noticeOfMsg(code: string): ErrorNotice {
  const msg = requireMsg(code);
  return msg.title ? { title: msg.title, description: msg.body } : { title: msg.body };
}

const STARTING_STATUS = new Set([502, 503, 504]);

/** Nội dung toast cho lỗi có MSG riêng; không có thì dùng `fallback` (MSG chung). */
function noticeOf(error: ApiError, fallback?: string): ErrorNotice {
  const msg = error.msg ?? (fallback ? requireMsg(fallback) : undefined);
  if (!msg) return { title: error.displayMessage ?? error.message };
  const body = fillMsgParams(msg.body, error.params);
  return msg.title ? { title: msg.title, description: body } : { title: body };
}

/**
 * Lỗi được xử lý chung (màn hình không phải làm gì):
 * - 401 → trang đăng nhập;
 * - 403 → toast nội dung backend trả ("Bạn không có quyền…");
 * - mất mạng, 5xx → toast "Mất kết nối" (MSG-A01-05), "Hệ thống đang bận" (MSG-A01-06) hoặc MSG
 *   riêng nếu có mã, kèm "Thử lại": query thì tải lại, mutation thì gửi lại đúng thao tác vừa lỗi.
 *   Tải dữ liệu mà gặp 502 / 503 / 504 (máy chủ đang khởi động) thì tự tải lại khi máy chủ chạy.
 *   Màn hình không vẽ banner; chưa có dữ liệu nào thì hiện `<LoadError>`.
 * Lỗi 4xx khác là lỗi nghiệp vụ: màn hình tự hiện (form dùng `applyApiErrorToForm`).
 */
export function createQueryClient(handlers: GlobalErrorHandlers): QueryClient {
  // Thao tác gửi dữ liệu mà toast "Thử lại" đang trỏ tới
  let retryable: object | null = null;
  const clearRetry = () => {
    if (!retryable) return;
    retryable = null;
    handlers.onRetryObsolete();
  };

  const onError = (error: unknown, meta: AppQueryMeta | undefined, retry: () => void): boolean => {
    if (meta?.silentError) return false;
    if (error instanceof NetworkError) {
      handlers.onConnectionError(noticeOfMsg(COMMON_MSG.network), retry);
      return true;
    }
    if (!(error instanceof ApiError)) return false;
    if (error.status >= 500) {
      handlers.onConnectionError(noticeOf(error, COMMON_MSG.serverBusy), retry);
      return true;
    }
    if (meta?.connectionErrorOnly) return false;
    if (error.status === 401) handlers.onUnauthorized();
    else if (error.status === 403) handlers.onErrorNotice(noticeOf(error));
    return false;
  };

  const reloadFailed = () =>
    void client.refetchQueries({ type: "active", predicate: (q) => q.state.status === "error" });

  let recovering = false;
  const recover = () => {
    if (recovering) return;
    recovering = true;
    void handlers.waitForServer().then((up) => {
      recovering = false;
      if (!up) return;
      // Toast của thao tác gửi dữ liệu thì để người dùng tự quyết
      if (!retryable) handlers.onRetryObsolete();
      reloadFailed();
    });
  };

  const mutationCache = new MutationCache({
    onMutate: clearRetry,
    onError: (error, variables, _ctx, mutation) => {
      const retry = () => void mutation.execute(variables).catch(() => undefined);
      if (onError(error, mutation.meta, retry)) retryable = mutation;
    },
  });
  // Đóng hộp thoại / rời màn thì không cho gửi lại thao tác đã bỏ
  mutationCache.subscribe((event) => {
    if (event.type === "observerRemoved" && event.mutation === retryable) clearRetry();
  });

  const client: QueryClient = new QueryClient({
    queryCache: new QueryCache({
      onError: (error, query) => {
        if (!onError(error, query.meta, reloadFailed)) return;
        retryable = null;
        if (error instanceof ApiError && STARTING_STATUS.has(error.status)) recover();
      },
    }),
    mutationCache,
    defaultOptions: {
      queries: { staleTime: 30_000, retry: shouldRetry },
      mutations: { retry: false },
    },
  });
  return client;
}
