import { render, screen } from "@testing-library/react";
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
});
