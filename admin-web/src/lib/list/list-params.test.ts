import { act, renderHook } from "@testing-library/react";
import { parseListParams, toListSearch, toPageQuery } from "./list-params";
import { useListParams } from "./use-list-params";

const replace = vi.fn();
let currentSearch = "";
vi.mock("next/navigation", () => ({
  useRouter: () => ({ replace }),
  usePathname: () => "/missions",
  useSearchParams: () => new URLSearchParams(currentSearch),
}));

const KEYS = ["status", "q"] as const;

describe("parseListParams / toListSearch", () => {
  it("đọc trang, cỡ trang, sắp xếp, bộ lọc; giá trị sai về mặc định", () => {
    const p = parseListParams(
      new URLSearchParams("page=3&size=50&sort=name,asc&status=ACTIVE&q=%20&other=x"),
      KEYS,
    );
    expect(p).toEqual({ page: 3, pageSize: 50, sort: "name,asc", filters: { status: "ACTIVE" } });

    const bad = parseListParams(new URLSearchParams("page=-1&size=7"), KEYS, {
      defaultSort: "createdAt,desc",
    });
    expect(bad).toEqual({ page: 1, pageSize: 20, sort: "createdAt,desc", filters: {} });
  });

  it("ghi ra URL gọn: bỏ giá trị mặc định", () => {
    const qs = toListSearch(
      { page: 1, pageSize: 20, sort: "createdAt,desc", filters: { status: "ACTIVE" } },
      { defaultSort: "createdAt,desc" },
    );
    expect(qs.toString()).toBe("status=ACTIVE");
    expect(toListSearch({ page: 2, pageSize: 100, sort: "name,asc", filters: {} }).toString()).toBe(
      "sort=name%2Casc&size=100&page=2",
    );
  });
});

describe("useListParams", () => {
  beforeEach(() => {
    replace.mockClear();
    currentSearch = "page=4&status=ACTIVE";
  });

  it("đổi bộ lọc thì về trang 1, giữ bộ lọc khác", () => {
    const { result } = renderHook(() => useListParams(KEYS));
    act(() => result.current.setFilter("q", " hồ gươm "));
    expect(replace).toHaveBeenCalledWith("/missions?status=ACTIVE&q=h%E1%BB%93+g%C6%B0%C6%A1m", {
      scroll: false,
    });
  });

  it("chuyển trang giữ bộ lọc; xóa lọc về đường dẫn gốc", () => {
    const { result } = renderHook(() => useListParams(KEYS));
    act(() => result.current.setPage(5));
    expect(replace).toHaveBeenLastCalledWith("/missions?status=ACTIVE&page=5", { scroll: false });
    act(() => result.current.clearFilters());
    expect(replace).toHaveBeenLastCalledWith("/missions", { scroll: false });
  });

  it("nhãn bộ lọc đang bật cho DataTable", () => {
    const { result } = renderHook(() => useListParams(KEYS));
    expect(result.current.activeCount).toBe(1);
    expect(
      result.current.activeFilterLabels({ status: "Trạng thái", q: "Từ khóa" }, (_, v) =>
        v === "ACTIVE" ? "Đang chạy" : v,
      ),
    ).toEqual(["Trạng thái: Đang chạy"]);
  });
});

describe("toPageQuery", () => {
  it("trang gửi API bắt đầu từ 1, không đổi chỉ số; không có sort thì bỏ khóa", () => {
    expect(toPageQuery({ page: 1, pageSize: 20, filters: {} })).toEqual({ page: 1, size: 20 });
    expect(toPageQuery({ page: 3, pageSize: 50, sort: "createdAt,desc", filters: {} })).toEqual({
      page: 3,
      size: 50,
      sort: "createdAt,desc",
    });
  });
});
