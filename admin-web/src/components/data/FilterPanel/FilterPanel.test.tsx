import { fireEvent, render, screen } from "@testing-library/react";
import { FilterPanel } from "./FilterPanel";

describe("FilterPanel", () => {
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
