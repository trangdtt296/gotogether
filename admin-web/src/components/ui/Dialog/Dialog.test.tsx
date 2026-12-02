import { render, screen } from "@testing-library/react";
import { Button } from "@/components/ui/Button/Button";
import { Dialog } from "./Dialog";

describe("Dialog", () => {
  it("hiện tiêu đề, mô tả, nút khi mở và có vai trò dialog", () => {
    render(
      <Dialog
        open
        onOpenChange={() => undefined}
        title="Xóa nhiệm vụ?"
        description="Nhiệm vụ chưa phát hành sẽ bị xóa."
        actions={<Button>Xóa</Button>}
      />,
    );
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(screen.getByText("Xóa nhiệm vụ?")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Xóa" })).toBeInTheDocument();
  });

  it("không hiện gì khi đóng", () => {
    render(<Dialog open={false} onOpenChange={() => undefined} title="Ẩn" actions={null} />);
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });
});
