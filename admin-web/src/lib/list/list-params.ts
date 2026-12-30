import { PAGE_SIZES, type PageSize } from "@/components/data/Pagination/Pagination";

/**
 * Trạng thái một màn danh sách, giữ trên URL (`?page=2&size=50&sort=createdAt,desc&status=ACTIVE`)
 * để F5, chia sẻ link, bấm Back đều giữ nguyên bộ lọc.
 */
export interface ListParams<F extends string = string> {
  /** Trang hiện tại, bắt đầu từ 1 – giống tham số `page` và `PageResponse.page` của API. */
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

/** Cỡ trang mặc định của danh sách phân trang ở API. */
const DEFAULT_PAGE_SIZE: PageSize = 10;

const isPageSize = (n: number): n is PageSize => (PAGE_SIZES as readonly number[]).includes(n);

/** Đọc trang và cỡ trang; giá trị sai (trang âm, cỡ trang lạ) về mặc định. */
export function readPaging(
  search: URLSearchParams,
  pageKey = "page",
  sizeKey = "size",
  defaultPageSize: PageSize = DEFAULT_PAGE_SIZE,
): { page: number; pageSize: PageSize } {
  const page = Number(search.get(pageKey));
  const size = Number(search.get(sizeKey));
  return {
    page: Number.isInteger(page) && page >= 1 ? page : 1,
    pageSize: isPageSize(size) ? size : defaultPageSize,
  };
}

/** Đọc trạng thái danh sách từ query string; giá trị sai (trang âm, cỡ trang lạ) về mặc định. */
export function parseListParams<F extends string>(
  search: URLSearchParams,
  filterKeys: readonly F[],
  { defaultPageSize = DEFAULT_PAGE_SIZE, defaultSort }: ListParamsOptions = {},
): ListParams<F> {
  const filters: Partial<Record<F, string>> = {};
  for (const key of filterKeys) {
    const value = search.get(key)?.trim();
    if (value) filters[key] = value;
  }
  return {
    ...readPaging(search, "page", "size", defaultPageSize),
    sort: search.get("sort") || defaultSort,
    filters,
  };
}

/** Ghi trạng thái danh sách ra query string; giá trị bằng mặc định thì bỏ cho URL gọn. */
export function toListSearch<F extends string>(
  params: ListParams<F>,
  { defaultPageSize = DEFAULT_PAGE_SIZE, defaultSort }: ListParamsOptions = {},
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

/** Tham số phân trang gửi API (`?page=1&size=20&sort=createdAt,desc`); trang bắt đầu từ 1 như backend. */
export function toPageQuery(params: ListParams): { page: number; size: number; sort?: string } {
  return {
    page: params.page,
    size: params.pageSize,
    ...(params.sort ? { sort: params.sort } : {}),
  };
}
