import { fireEvent, render, screen } from "@testing-library/react";
import { Button } from "./Button";

describe("Button", () => {
  it("hiện nhãn và gọi onClick", () => {
    const onClick = vi.fn();
    render(<Button onClick={onClick}>Lưu</Button>);
    fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
    expect(onClick).toHaveBeenCalledTimes(1);
  });

  it("không gọi onClick khi disabled", () => {
    const onClick = vi.fn();
    render(
      <Button onClick={onClick} disabled>
        Lưu
      </Button>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
    expect(onClick).not.toHaveBeenCalled();
  });
});
