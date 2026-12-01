import { fillMsgParams, getMsg, type MsgInfo, type MsgParams } from "./messages";

/**
 * Lỗi API theo RFC 9457 ProblemDetail; `code` là mã MSG của SRS (vd MSG-A04-02), `params` là giá
 * trị cho chỗ trống `{tên}` trong nội dung MSG (QĐ-47).
 */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string | undefined,
    readonly detail: string | undefined,
    readonly requestId: string | undefined,
    readonly params: MsgParams = {},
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

/** Lỗi không kết nối được máy chủ: hiện banner "Mất kết nối" đầu trang (MSG-Axx "Mất kết nối"). */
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
}

/** Đổi body lỗi (ProblemDetail) của backend thành {@link ApiError}. */
export function toApiError(status: number, body: unknown): ApiError {
  const p = (body && typeof body === "object" ? body : {}) as ProblemBody;
  return new ApiError(status, p.code, p.detail, p.requestId, p.params ?? {});
}
