import { env } from "./env";
import { getMsg, type MsgInfo } from "./messages";

/** Lỗi API theo RFC 9457 ProblemDetail; `code` là mã MSG của SRS (vd MSG-A04-02). */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string | undefined,
    readonly detail: string | undefined,
    readonly requestId: string | undefined,
  ) {
    super(detail ?? `HTTP ${status}`);
    this.name = "ApiError";
  }

  /** Nội dung thông báo theo SRS (nếu có mã). */
  get msg(): MsgInfo | undefined {
    return this.code ? getMsg(this.code) : undefined;
  }
}

/** Lỗi không kết nối được máy chủ (MSG "Mất kết nối"). */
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
}

export async function apiFetch<T>(path: string, init: RequestInit = {}): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`${env.apiBaseUrl}${path}`, {
      ...init,
      credentials: "include",
      headers: { Accept: "application/json", "Accept-Language": "vi", ...init.headers },
    });
  } catch {
    throw new NetworkError();
  }
  if (!res.ok) {
    const body = (await res.json().catch(() => ({}))) as ProblemBody;
    throw new ApiError(res.status, body.code, body.detail, body.requestId);
  }
  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}
