import { act, renderHook } from "@testing-library/react";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { useClientTable } from "./use-client-table";

vi.mock("next/navigation", () => ({ useSearchParams: () => useTestSearchParams() }));
afterEach(() => openUrl("/"));

interface Row {
  name: string;
  points: number | null;
}
const rows: Row[] = [
  { name: "Đà Nẵng", points: 2 },
  { name: "Hà Nội", points: null },
  ...Array.from({ length: 11 }, (_, i) => ({ name: `Thành phố ${i}`, points: i })),
];
const options = {
  columns: [{ key: "points", header: "Điểm", cell: () => null, sortValue: (r: Row) => r.points }],
  searchText: (r: Row) => r.name,
};

describe("useClientTable", () => {
  it("phân trang, tìm không dấu và về trang 1", () => {
    const { result } = renderHook(() => useClientTable(rows, options));
    expect(result.current.table.rows).toHaveLength(10);
    act(() => result.current.pagination.onPageChange(2));
    expect(result.current.table.rows).toHaveLength(3);
    act(() => result.current.filterPanel.onApply({ q: "da nang" }));
    expect(result.current.pagination.page).toBe(1);
    expect(result.current.table.rows?.map((r) => r.name)).toEqual(["Đà Nẵng"]);
  });

  it("sắp xếp giảm dần vẫn để ô trống ở cuối", () => {
    const { result } = renderHook(() => useClientTable(rows, options));
    act(() => result.current.table.onSortChange({ key: "points", direction: "desc" }));
    act(() => result.current.pagination.onPageSizeChange(20));
    expect(result.current.table.rows?.[0]?.points).toBe(10);
    expect(result.current.table.rows?.at(-1)?.name).toBe("Hà Nội");
  });

  const status = {
    ...options,
    filters: [
      {
        key: "status",
        label: "Trạng thái",
        options: [{ value: "scored", label: "Có điểm" }],
        match: (r: Row) => r.points !== null,
      },
    ],
  };

  it("ghi từ khóa, bộ lọc, sắp xếp, trang lên URL và giữ tham số khác", () => {
    openUrl("/legal?doc=terms");
    const { result } = renderHook(() => useClientTable(rows, status));
    act(() => result.current.filterPanel.onApply({ status: "scored" }));
    act(() => result.current.table.onSortChange({ key: "points", direction: "desc" }));
    act(() => result.current.pagination.onPageChange(2));
    expect(window.location.search).toBe("?doc=terms&status=scored&sort=points%2Cdesc&page=2");
    act(() => result.current.table.onClearFilters());
    expect(window.location.search).toBe("?doc=terms&sort=points%2Cdesc");
  });

  it("mở link có sẵn thì hiện đúng bộ lọc, thứ tự và trang; giá trị lạ thì bỏ qua", () => {
    openUrl("/x?status=scored&sort=points,desc&page=2");
    const { result, unmount } = renderHook(() => useClientTable(rows, status));
    expect(result.current.pagination.page).toBe(2);
    expect(result.current.table.rows?.map((r) => r.points)).toEqual([1, 0]);
    expect(result.current.table.activeFilters).toEqual(["Trạng thái: Có điểm"]);
    unmount();

    openUrl("/x?status=hong&page=-3&size=7");
    const other = renderHook(() => useClientTable(rows, status)).result.current;
    expect(other.pagination).toMatchObject({ page: 1, pageSize: 10, total: 13 });
    expect(other.table.activeFilters).toEqual([]);
  });
});
