import { fireEvent, render, screen } from "@testing-library/react";
import { FilterBar } from "./FilterBar";

describe("FilterBar", () => {
  it("chỉ hiện Xóa lọc khi có bộ lọc đang bật", () => {
    const onClear = vi.fn();
    const { rerender } = render(
      <FilterBar activeCount={0} onClear={onClear}>
        <input aria-label="Từ khóa" />
      </FilterBar>,
    );
    expect(screen.getByRole("search")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Xóa lọc" })).toBeNull();

    rerender(
      <FilterBar activeCount={2} onClear={onClear}>
        <input aria-label="Từ khóa" />
      </FilterBar>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Xóa lọc" }));
    expect(onClear).toHaveBeenCalledOnce();
  });
});
