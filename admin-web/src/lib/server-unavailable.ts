/** Next giữ nguyên `digest` khi chuyển lỗi từ server xuống trình duyệt (nội dung lỗi thì bị ẩn). */
export const SERVER_UNAVAILABLE = "SERVER_UNAVAILABLE";

/** Máy chủ lỗi hoặc đang khởi động khi dựng trang ở server. */
export class ServerUnavailableError extends Error {
  readonly digest = SERVER_UNAVAILABLE;

  constructor() {
    super("Máy chủ chưa phản hồi.");
    this.name = "ServerUnavailableError";
  }
}
