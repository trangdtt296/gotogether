import { render, screen } from "@testing-library/react";
import { Badge, CountBadge, DifficultyBadge } from "./Badge";
import { Button } from "@/components/ui/Button/Button";
import { Input } from "@/components/ui/Input/Input";

describe("Badge", () => {
  it("luôn có chữ kèm chấm, không chỉ màu", () => {
    const { container } = render(<Badge tone="success">Đã duyệt</Badge>);
    expect(screen.getByText("Đã duyệt")).toBeInTheDocument();
    expect(container.querySelector("[aria-hidden]")).not.toBeNull();
  });

  it("độ khó Khó có 3 chấm và chữ", () => {
    const { container } = render(<DifficultyBadge difficulty="hard" points="3 điểm" />);
    expect(screen.getByText("Khó · 3 điểm")).toBeInTheDocument();
    expect(container.querySelectorAll("i")).toHaveLength(3);
  });

  it("số đếm tối đa 99+", () => {
    render(<CountBadge count={120} />);
    expect(screen.getByText("99+")).toBeInTheDocument();
  });
});

describe("Button / Input", () => {
  it("loading thì disabled và báo aria-busy", () => {
    render(<Button loading>Lưu</Button>);
    const btn = screen.getByRole("button", { name: "Lưu" });
    expect(btn).toBeDisabled();
    expect(btn).toHaveAttribute("aria-busy", "true");
  });

  it("ô lỗi có aria-invalid và aria-describedby trỏ tới chữ lỗi", () => {
    render(<Input label="Email" name="email" error="Email không hợp lệ" />);
    const input = screen.getByLabelText("Email");
    expect(input).toHaveAttribute("aria-invalid", "true");
    expect(document.getElementById(input.getAttribute("aria-describedby")!)).toHaveTextContent(
      "Email không hợp lệ",
    );
  });

  it("trường bị khóa hiện chỉ đọc kèm lý do", () => {
    render(<Input label="Độ khó" name="difficulty" lockedReason="Khóa ở mức Dễ (ADM-04)" />);
    expect(screen.getByLabelText("Độ khó")).toHaveAttribute("readonly");
    expect(screen.getByText("Khóa ở mức Dễ (ADM-04)")).toBeInTheDocument();
  });
});
