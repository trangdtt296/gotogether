import { fireEvent, render, screen } from "@testing-library/react";
import { ConfirmDialog } from "./ConfirmDialog";

describe("ConfirmDialog", () => {
  it("chỉ bật nút xác nhận khi gõ đúng chuỗi (ADM-15/16)", () => {
    const onConfirm = vi.fn();
    render(
      <ConfirmDialog
        open
        onOpenChange={() => undefined}
        title="Khóa tài khoản?"
        description="Người dùng sẽ không đăng nhập được."
        confirmLabel="Khóa"
        destructive
        requireTyping="KHOA"
        onConfirm={onConfirm}
      />,
    );
    const confirm = screen.getByRole("button", { name: "Khóa" });
    expect(confirm).toBeDisabled();
    fireEvent.change(screen.getByLabelText('Gõ "KHOA" để xác nhận'), { target: { value: "KHOA" } });
    expect(confirm).toBeEnabled();
    fireEvent.click(confirm);
    expect(onConfirm).toHaveBeenCalledWith(undefined);
  });

  it("gửi kèm lý do khi bắt buộc nhập lý do", () => {
    const onConfirm = vi.fn();
    render(
      <ConfirmDialog
        open
        onOpenChange={() => undefined}
        title="Từ chối đề xuất?"
        description="Người đề xuất sẽ nhận thông báo."
        confirmLabel="Từ chối"
        requireReason={{ label: "Lý do", minLength: 5 }}
        onConfirm={onConfirm}
      />,
    );
    fireEvent.change(screen.getByLabelText(/Lý do/), { target: { value: "Trùng nhiệm vụ" } });
    fireEvent.click(screen.getByRole("button", { name: "Từ chối" }));
    expect(onConfirm).toHaveBeenCalledWith("Trùng nhiệm vụ");
  });
});
