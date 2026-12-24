import { fireEvent, render, screen } from "@testing-library/react";
import { FilterPanel } from "./FilterPanel";

describe("FilterPanel", () => {
  it("hiện đủ mọi bộ lọc, không có nút thu gọn; ô có điều kiện hiện theo ô đang chọn", () => {
    const fields = ["a", "b", "c", "d"].map((key) => ({ key, label: `Lọc ${key}`, options: [] }));
    render(
      <FilterPanel
        search={{ key: "q", label: "Tìm kiếm", placeholder: "Từ khóa" }}
        fields={[
          ...fields,
          {
            key: "from",
            toKey: "to",
            label: "Gửi trong khoảng",
            type: "dateRange",
            visibleWhen: (d) => d.q === "x",
          },
        ]}
        values={{}}
        onApply={vi.fn()}
      />,
    );
    expect(screen.getAllByRole("combobox")).toHaveLength(4);
    expect(screen.getAllByRole("button")).toHaveLength(1);
    expect(screen.queryByRole("button", { name: /Gửi trong khoảng/ })).toBeNull();
    fireEvent.change(screen.getByPlaceholderText("Từ khóa"), { target: { value: "x" } });
    expect(screen.getByRole("button", { name: /Gửi trong khoảng/ })).toBeInTheDocument();
  });

  it("chỉ lọc khi bấm Tìm kiếm; Xóa lọc trả về rỗng", () => {
    const onApply = vi.fn();
    const props = {
      search: { key: "q", label: "Tìm kiếm", placeholder: "Từ khóa" },
      fields: [],
      onApply,
    };
    const { rerender } = render(<FilterPanel {...props} values={{}} />);
    expect(screen.queryByRole("button", { name: "Xóa lọc" })).toBeNull();

    fireEvent.change(screen.getByPlaceholderText("Từ khóa"), { target: { value: "huế" } });
    expect(onApply).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Tìm kiếm" }));
    expect(onApply).toHaveBeenLastCalledWith({ q: "huế" });

    rerender(<FilterPanel {...props} values={{ q: "huế" }} />);
    fireEvent.click(screen.getByRole("button", { name: "Xóa lọc" }));
    expect(onApply).toHaveBeenLastCalledWith({});
  });
});
