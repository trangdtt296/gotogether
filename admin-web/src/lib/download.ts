import { API_PROXY_PATH } from "@/lib/env";
import { NetworkError, toApiError } from "@/lib/http";

/** Lưu một tệp đã có trong bộ nhớ xuống máy với tên cho trước. */
export function saveFile(file: Blob, fileName: string): void {
  const url = URL.createObjectURL(file);
  const link = document.createElement("a");
  link.href = url;
  link.download = fileName;
  link.click();
  // Để trình duyệt kịp bắt đầu tải rồi mới giải phóng
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
}

/**
 * Tải tệp từ API qua BFF (GET) rồi lưu xuống máy. Lỗi ném ra giống `unwrap`: mất mạng là
 * {@link NetworkError}, lỗi HTTP là `ApiError`.
 */
export async function downloadFile(path: string, fileName: string): Promise<void> {
  const response = await fetch(`${API_PROXY_PATH}${path}`).catch(() => {
    throw new NetworkError();
  });
  if (!response.ok) throw toApiError(response.status, await response.json().catch(() => null));
  saveFile(await response.blob(), fileName);
}
