import { fireEvent, render, screen } from "@testing-library/react";
import { Input } from "./Input";

describe("Input type=password", () => {
  it("có nút con mắt ẩn / hiện mật khẩu", () => {
    render(<Input label="Mật khẩu" name="password" type="password" />);
    const input = screen.getByLabelText("Mật khẩu");
    expect(input.getAttribute("type")).toBe("password");

    fireEvent.click(screen.getByRole("button", { name: "Hiện mật khẩu" }));
    expect(input.getAttribute("type")).toBe("text");

    fireEvent.click(screen.getByRole("button", { name: "Ẩn mật khẩu" }));
    expect(input.getAttribute("type")).toBe("password");
  });

  it("ô thường không có nút con mắt", () => {
    render(<Input label="Email" name="email" type="email" />);
    expect(screen.queryByRole("button")).toBeNull();
  });
});
