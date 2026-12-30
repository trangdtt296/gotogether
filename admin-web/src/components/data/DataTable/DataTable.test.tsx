import { fireEvent, render, screen } from "@testing-library/react";
import { DataTable, type Column } from "./DataTable";

interface Row {
  id: string;
  name: string;
  points: number;
}

const columns: Column<Row>[] = [
  { key: "id", header: "Mã", cell: (r) => r.id, mono: true },
  { key: "name", header: "Tên", cell: (r) => r.name },
  { key: "points", header: "Điểm", cell: (r) => r.points, numeric: true },
];
const rows: Row[] = [
  { id: "HN-01", name: "Đi bộ Hồ Tây", points: 1 },
  { id: "HN-02", name: "Ăn phở Bát Đàn", points: 2 },
];
const empty = { title: "Chưa có nhiệm vụ", description: "Tạo nhiệm vụ đầu tiên." };

describe("DataTable", () => {
  it("hiện dữ liệu", () => {
    render(
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        empty={empty}
      />,
    );
    expect(screen.getByRole("table", { name: "Nhiệm vụ" })).toBeInTheDocument();
    expect(screen.getByText("Ăn phở Bát Đàn")).toBeInTheDocument();
  });

  it("đang tải kết quả mới: giữ dòng cũ và báo đang tải", () => {
    const table = (refreshing: boolean) => (
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        empty={empty}
        refreshing={refreshing}
      />
    );
    const { rerender } = render(table(true));
    expect(screen.getByText("Ăn phở Bát Đàn")).toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("Đang tải");
    expect(screen.getByRole("table")).toHaveAttribute("aria-busy", "true");
    rerender(table(false));
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
    expect(screen.getByRole("table")).not.toHaveAttribute("aria-busy");
  });

  it("phân biệt chưa có dữ liệu với không có kết quả sau khi lọc", () => {
    const onClear = vi.fn();
    const { rerender } = render(
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={[]}
        getRowId={(r) => r.id}
        empty={empty}
      />,
    );
    expect(screen.getByText("Chưa có nhiệm vụ")).toBeInTheDocument();
    rerender(
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={[]}
        getRowId={(r) => r.id}
        empty={empty}
        activeFilters={["Hà Nội"]}
        onClearFilters={onClear}
      />,
    );
    expect(screen.getByText("Đang lọc theo: Hà Nội.")).toBeInTheDocument();
    expect(screen.getByRole("columnheader", { name: "Tên" })).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Xóa lọc" }));
    expect(onClear).toHaveBeenCalled();
  });

  it("lỗi tải khi chưa có dữ liệu thì hiện khung Thử lại", () => {
    const onRetry = vi.fn();
    render(
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={undefined}
        getRowId={(r) => r.id}
        empty={empty}
        error={{ message: "Không tải được dữ liệu", onRetry }}
      />,
    );
    expect(screen.getByRole("status")).toHaveTextContent("Không tải được dữ liệu");
    fireEvent.click(screen.getByRole("button", { name: "Thử lại" }));
    expect(onRetry).toHaveBeenCalled();
  });

  it("loading giữ 6 hàng skeleton", () => {
    render(
      <DataTable
        label="Nhiệm vụ"
        columns={columns}
        rows={undefined}
        loading
        getRowId={(r) => r.id}
        empty={empty}
      />,
    );
    expect(screen.getAllByRole("row")).toHaveLength(7);
  });
});
