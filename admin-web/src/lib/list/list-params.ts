import { PAGE_SIZES, type PageSize } from "@/components/data/Pagination/Pagination";

/**
 * Trạng thái một màn danh sách, giữ trên URL (`?page=2&size=50&sort=createdAt,desc&status=ACTIVE`)
 * để F5, chia sẻ link, bấm Back đều giữ nguyên bộ lọc.
 */
export interface ListParams<F extends string = string> {
  /** Trang hiện tại, bắt đầu từ 1 (đổi sang chỉ số của API ở `features/<feature>/api.ts`). */
  page: number;
  pageSize: PageSize;
  /** Dạng `field,asc` / `field,desc`; không có thì theo mặc định của màn. */
  sort?: string;
  /** Bộ lọc đang bật; ô trống thì không có khóa. */
  filters: Partial<Record<F, string>>;
}

export interface ListParamsOptions {
  defaultPageSize?: PageSize;
  defaultSort?: string;
}

const isPageSize = (n: number): n is PageSize => (PAGE_SIZES as readonly number[]).includes(n);

/** Đọc trạng thái danh sách từ query string; giá trị sai (trang âm, cỡ trang lạ) về mặc định. */
export function parseListParams<F extends string>(
  search: URLSearchParams,
  filterKeys: readonly F[],
  { defaultPageSize = PAGE_SIZES[0], defaultSort }: ListParamsOptions = {},
): ListParams<F> {
  const page = Number(search.get("page"));
  const size = Number(search.get("size"));
  const filters: Partial<Record<F, string>> = {};
  for (const key of filterKeys) {
    const value = search.get(key)?.trim();
    if (value) filters[key] = value;
  }
  return {
    page: Number.isInteger(page) && page >= 1 ? page : 1,
    pageSize: isPageSize(size) ? size : defaultPageSize,
    sort: search.get("sort") || defaultSort,
    filters,
  };
}

/** Ghi trạng thái danh sách ra query string; giá trị bằng mặc định thì bỏ cho URL gọn. */
export function toListSearch<F extends string>(
  params: ListParams<F>,
  { defaultPageSize = PAGE_SIZES[0], defaultSort }: ListParamsOptions = {},
): URLSearchParams {
  const search = new URLSearchParams();
  for (const [key, value] of Object.entries(params.filters) as [F, string | undefined][]) {
    if (value) search.set(key, value);
  }
  if (params.sort && params.sort !== defaultSort) search.set("sort", params.sort);
  if (params.pageSize !== defaultPageSize) search.set("size", String(params.pageSize));
  if (params.page > 1) search.set("page", String(params.page));
  return search;
}
