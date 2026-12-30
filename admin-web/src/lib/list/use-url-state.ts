"use client";

import { useSearchParams } from "next/navigation";
import type { PageSize } from "@/components/data/Pagination/Pagination";
import { readPaging } from "./list-params";

const hrefOf = (query: URLSearchParams | string) =>
  `${window.location.pathname}${String(query) && `?${query}`}`;

/**
 * Đổi phần `?…` của trang đang mở. Dùng thay `router.replace` / `router.push` khi vẫn ở cùng trang:
 * router gọi lại máy chủ web rồi mới đổi URL, nên API phải chờ thêm một lượt.
 */
export const replaceQuery = (query: URLSearchParams | string) =>
  window.history.replaceState(null, "", hrefOf(query));

/** Như `replaceQuery` nhưng thêm một bước lịch sử: bấm Back thì quay lại. */
export const pushQuery = (query: URLSearchParams | string) =>
  window.history.pushState(null, "", hrefOf(query));

/** Ghi vài tham số lên URL, giữ nguyên các tham số khác; giá trị trống thì bỏ khỏi URL. */
function setUrlState(patch: Record<string, string | undefined>) {
  // Đọc từ thanh địa chỉ, không từ lần render trước, để hai lần ghi liền nhau không đè mất nhau
  const next = new URLSearchParams(window.location.search);
  for (const [key, value] of Object.entries(patch)) {
    if (value) next.set(key, value);
    else next.delete(key);
  }
  if (String(next) !== String(new URLSearchParams(window.location.search))) replaceQuery(next);
}

/**
 * Trạng thái giao diện nằm trên URL (bộ lọc, tab, trang), để tải lại, chia sẻ link hay đăng nhập lại
 * vẫn giữ nguyên. Dùng khi trình duyệt tự xử lý được: `replaceState` không gọi lại máy chủ web như
 * `router.replace`. Danh sách phân trang ở API dùng `useListParams`.
 */
export function useUrlState() {
  return [useSearchParams(), setUrlState] as const;
}

/** Trang và cỡ trang trên URL; màn đã dùng `page` cho danh sách chính thì truyền tên khác. */
export function useUrlPaging(pageKey = "page", sizeKey = "size") {
  const [search, setUrl] = useUrlState();
  return {
    ...readPaging(search, pageKey, sizeKey),
    setPage: (page: number) => setUrl({ [pageKey]: page > 1 ? String(page) : undefined }),
    setPageSize: (size: PageSize) => setUrl({ [sizeKey]: String(size), [pageKey]: undefined }),
  };
}

/** Tab và trang của phần lịch sử trong hồ sơ (ADM-16, ADM-17), tách khỏi `page` của danh sách. */
export const HISTORY_PARAMS = {
  tab: "historyTab",
  page: "historyPage",
  size: "historySize",
} as const;

/** Tab lịch sử đang mở; đổi tab thì về trang 1. */
export function useHistoryTab(ids: readonly string[]) {
  const [search, setUrl] = useUrlState();
  const current = search.get(HISTORY_PARAMS.tab);
  return {
    value: current && ids.includes(current) ? current : ids[0]!,
    onValueChange: (tab: string) =>
      setUrl({ [HISTORY_PARAMS.tab]: tab, [HISTORY_PARAMS.page]: undefined }),
  };
}
