import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render, screen } from "@testing-library/react";
import type { AdminRole } from "@/lib/auth/permissions";
import { SessionProvider } from "@/lib/auth/session-context";
import { Sidebar } from "./Sidebar";

vi.mock("next/navigation", () => ({ usePathname: () => "/moderation/123" }));

const renderFor = (role: AdminRole) =>
  render(
    <QueryClientProvider client={new QueryClient()}>
      <SessionProvider session={{ email: "a@gotogether.vn", role }}>
        <Sidebar />
      </SessionProvider>
    </QueryClientProvider>,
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

  it("nhóm Tài trợ (phát triển sau) tạm ẩn khỏi menu", () => {
    renderFor("ADMIN");
    expect(screen.queryByText("Tài trợ")).toBeNull();
    expect(screen.queryByRole("link", { name: "Voucher" })).toBeNull();
  });
});
