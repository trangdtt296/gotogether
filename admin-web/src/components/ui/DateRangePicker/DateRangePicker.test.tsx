import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { addMonths, monthCells } from "./calendar";
import { DateRangePicker, type DateRange } from "./DateRangePicker";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);

function renderPicker(value: DateRange = { from: "2026-12-05", to: "2026-12-10" }) {
  const onChange = vi.fn();
  render(<DateRangePicker label="Ngày gửi" value={value} max="2026-12-24" onChange={onChange} />);
  fireEvent.click(screen.getByRole("button", { name: /Ngày gửi/ }));
  return onChange;
}
const day = (name: string) => screen.getByRole("button", { name });

describe("DateRangePicker", () => {
  it("một ô hiện cả khoảng, mở ra lịch 2 tháng", () => {
    renderPicker();
    expect(screen.getByText("05/12/2026 – 10/12/2026")).toBeInTheDocument();
    expect(screen.getByRole("group", { name: "Tháng 11/2026" })).toBeInTheDocument();
    expect(screen.getByRole("group", { name: "Tháng 12/2026" })).toBeInTheDocument();
  });

  it("bấm ngày đầu chưa đổi giá trị, bấm ngày thứ hai mới trả đủ hai ngày và đóng lịch", () => {
    const onChange = renderPicker();
    fireEvent.click(day("28/11/2026"));
    expect(onChange).not.toHaveBeenCalled();
    expect(screen.getByText("Chọn ngày kết thúc")).toBeInTheDocument();
    fireEvent.click(day("03/12/2026"));
    expect(onChange).toHaveBeenCalledWith({ from: "2026-11-28", to: "2026-12-03" });
    expect(screen.queryByRole("group", { name: "Tháng 12/2026" })).toBeNull();
  });

  it("bấm ngày cuối trước thì tự đổi thứ tự; bấm hai lần một ngày là đúng ngày đó", () => {
    const onChange = renderPicker();
    fireEvent.click(day("20/12/2026"));
    fireEvent.click(day("15/12/2026"));
    expect(onChange).toHaveBeenLastCalledWith({ from: "2026-12-15", to: "2026-12-20" });
    fireEvent.click(screen.getByRole("button", { name: /Ngày gửi/ }));
    fireEvent.click(day("01/12/2026"));
    fireEvent.click(day("01/12/2026"));
    expect(onChange).toHaveBeenLastCalledWith({ from: "2026-12-01", to: "2026-12-01" });
  });

  it("mới chọn một ngày mà đóng lịch thì giữ nguyên; Xóa ngày thì bỏ cả hai", () => {
    const onChange = renderPicker();
    fireEvent.click(day("20/12/2026"));
    fireEvent.keyDown(day("20/12/2026"), { key: "Escape" });
    expect(onChange).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: /Ngày gửi/ }));
    fireEvent.click(screen.getByRole("button", { name: "Xóa ngày" }));
    expect(onChange).toHaveBeenCalledWith({ from: "", to: "" });
  });

  it("không chọn được ngày sau giới hạn; phím mũi tên chuyển ngày, dừng ở giới hạn", async () => {
    renderPicker({ from: "", to: "2026-12-20" });
    expect(day("25/12/2026")).toBeDisabled();
    expect(screen.getByRole("button", { name: "Tháng sau" })).toBeDisabled();
    fireEvent.keyDown(day("20/12/2026"), { key: "ArrowDown" });
    await waitFor(() => expect(day("24/12/2026")).toHaveFocus());
    fireEvent.keyDown(day("24/12/2026"), { key: "PageUp" });
    await waitFor(() => expect(day("24/11/2026")).toHaveFocus());
  });
});

describe("calendar", () => {
  it("tuần bắt đầu Thứ Hai, tháng ngắn thì lấy ngày cuối tháng", () => {
    // 01/12/2026 là Thứ Ba
    expect(monthCells("2026-12-01").slice(0, 2)).toEqual([null, "2026-12-01"]);
    expect(monthCells("2028-02-01").filter(Boolean)).toHaveLength(29);
    expect(addMonths("2026-12-31", 2)).toBe("2027-02-28");
  });
});
