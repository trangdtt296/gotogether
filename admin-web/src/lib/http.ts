import {
  COMMON_MSG,
  fillMsgParams,
  getMsg,
  requireMsg,
  type MsgInfo,
  type MsgParams,
} from "./messages";

/** Lỗi của một ô nhập do backend trả (lỗi kiểm tra dữ liệu `400`, `ProblemDetail.errors`). */
export interface FieldError {
  field: string;
  message: string;
}

/**
 * Lỗi API theo RFC 9457 ProblemDetail; `code` là mã MSG của SRS (vd MSG-A04-02), `params` là giá
 * trị cho chỗ trống `{tên}` trong nội dung MSG (QĐ-47), `fieldErrors` là lỗi theo từng ô.
 */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string | undefined,
    readonly detail: string | undefined,
    readonly requestId: string | undefined,
    readonly params: MsgParams = {},
    readonly fieldErrors: FieldError[] = [],
  ) {
    super(detail ?? `HTTP ${status}`);
    this.name = "ApiError";
  }

  /** Nội dung thông báo theo SRS (nếu có mã). */
  get msg(): MsgInfo | undefined {
    return this.code ? getMsg(this.code) : undefined;
  }

  /** Nội dung MSG đã điền tham số; không có MSG thì dùng `detail` của backend. */
  get displayMessage(): string | undefined {
    const body = this.msg?.body;
    return body ? fillMsgParams(body, this.params) : this.detail;
  }
}

/** Lỗi không kết nối được máy chủ: hiện banner "Mất kết nối" đầu trang (MSG-A01-05). */
export class NetworkError extends Error {
  constructor() {
    super("Mất kết nối tới máy chủ.");
    this.name = "NetworkError";
  }
}

interface ProblemBody {
  detail?: string;
  code?: string;
  requestId?: string;
  params?: MsgParams;
  errors?: unknown;
}

function parseFieldErrors(value: unknown): FieldError[] {
  if (!Array.isArray(value)) return [];
  return value.filter(
    (e): e is FieldError =>
      !!e && typeof e === "object" && typeof e.field === "string" && typeof e.message === "string",
  );
}

/** Đổi body lỗi (ProblemDetail) của backend thành {@link ApiError}. */
export function toApiError(status: number, body: unknown): ApiError {
  const p = (body && typeof body === "object" ? body : {}) as ProblemBody;
  return new ApiError(
    status,
    p.code,
    p.detail,
    p.requestId,
    p.params ?? {},
    parseFieldErrors(p.errors),
  );
}

/**
 * Chữ hiển thị cho một lỗi bất kỳ, dùng khi màn hình tự hiện lỗi tại chỗ (vd `DataTable.error`):
 * - mất mạng → nội dung "Mất kết nối" (MSG-A01-05);
 * - lỗi có mã MSG → nội dung MSG đã điền tham số;
 * - 5xx không có mã, lỗi lạ → "Hệ thống đang bận" (MSG-A01-06);
 * - 4xx không có mã → `detail` backend trả (đã là tiếng Việt).
 * Không hiện chữ kỹ thuật kiểu "HTTP 500".
 */
export function errorMessageOf(error: unknown): string {
  if (error instanceof NetworkError) return requireMsg(COMMON_MSG.network).body;
  const serverBusy = () => requireMsg(COMMON_MSG.serverBusy).body;
  if (!(error instanceof ApiError)) return serverBusy();
  if (error.msg) return fillMsgParams(error.msg.body, error.params);
  if (error.status >= 500) return serverBusy();
  return error.detail ?? serverBusy();
}
