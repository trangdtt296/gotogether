import { Banner } from "@/components/ui";
import { errorMessageOf, isBusinessError } from "@/lib/http";

/** Lỗi nghiệp vụ khi gửi thao tác, hiện trong hộp thoại. Mất mạng, máy chủ lỗi đã báo bằng toast. */
export function ActionError({ error }: { error: unknown }) {
  return isBusinessError(error) ? <Banner tone="danger">{errorMessageOf(error)}</Banner> : null;
}
