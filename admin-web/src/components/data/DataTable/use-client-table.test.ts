import { act, renderHook } from "@testing-library/react";
import { useClientTable } from "./use-client-table";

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
});
