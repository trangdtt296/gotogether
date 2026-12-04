import { render, screen } from "@testing-library/react";
import type { AdminRole } from "@/lib/auth/permissions";
import { SessionProvider } from "@/lib/auth/session-context";
import { Sidebar } from "./Sidebar";

vi.mock("next/navigation", () => ({ usePathname: () => "/moderation/123" }));

const renderFor = (role: AdminRole) =>
  render(
    <SessionProvider session={{ email: "a@gotogether.vn", role }}>
      <Sidebar />
    </SessionProvider>,
  );

describe("Sidebar", () => {
  it("chỉ hiện các màn vai trò được xem (ADM-23)", () => {
    renderFor("MODERATOR");
    expect(screen.getByRole("link", { name: "Báo cáo vi phạm" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Người dùng" })).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "Kho nhiệm vụ" })).toBeNull();
    expect(screen.queryByRole("link", { name: /Tham số hệ thống/ })).toBeNull();
  });

  it("mục đang mở (cả trang con) có aria-current", () => {
    renderFor("MODERATOR");
    expect(screen.getByRole("link", { name: "Báo cáo vi phạm" })).toHaveAttribute(
      "aria-current",
      "page",
    );
    expect(screen.getByRole("link", { name: "Người dùng" })).not.toHaveAttribute("aria-current");
  });

  it("mục phát triển sau hiện mờ, không bấm được, kèm chú thích cuối menu", () => {
    renderFor("ADMIN");
    expect(screen.queryByRole("link", { name: /Voucher/ })).toBeNull();
    const voucher = screen.getByTitle("ADM-09 · Voucher");
    expect(voucher).toHaveAttribute("aria-disabled", "true");
    expect(voucher).toHaveTextContent("Voucher");
    expect(screen.getByText("Phát triển sau", { selector: "p" })).toBeInTheDocument();
  });
});
