import { fireEvent, render, screen } from "@testing-library/react";
import AdminNotFound from "./(admin)/not-found";
import NotFound from "./not-found";

describe("Trang 404", () => {
  it.each([
    ["địa chỉ không có", NotFound],
    ["trong khung quản trị", AdminNotFound],
  ])("%s: chữ tiếng Việt và nút về trang chính", (_, Page) => {
    render(<Page />);
    expect(screen.getByRole("heading", { name: "Không tìm thấy trang" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Về trang chính" })).toHaveAttribute("href", "/");
  });

  it("bấm con tem thì đóng tem khác kèm câu mới", () => {
    render(<NotFound />);
    expect(screen.getByText("Quay xe thôi!")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Đóng con tem khác" }));
    expect(screen.queryByText("Quay xe thôi!")).not.toBeInTheDocument();
    expect(screen.getByText("Lỡ lạc rồi, làm ly cà phê đã.")).toBeInTheDocument();
  });
});
