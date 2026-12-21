import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { AuditLogScreen } from "./AuditLogScreen";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/audit-log",
  useSearchParams: () => new URLSearchParams("action=SYSTEM_PARAMETER_UPDATE"),
}));

const entry = {
  id: 1,
  occurredAt: "2026-12-20T03:00:00Z",
  actor: "quantri@gotogether.vn",
  actorRole: "ADMIN",
  ipAddress: "10.0.0.7",
  action: "SYSTEM_PARAMETER_UPDATE",
  targetType: "SYSTEM_PARAMETER",
  targetId: "auth.password_max_failures",
  targetName: "Số lần sai mật khẩu tối đa",
  oldValue: "5",
  newValue: "3",
  reason: null,
};

function renderScreen() {
  server.use(
    http.get("*/admin/audit-logs/filters", () =>
      HttpResponse.json({
        accounts: [{ id: "1", email: "quantri@gotogether.vn" }],
        actions: ["SYSTEM_PARAMETER_UPDATE"],
        targetTypes: ["SYSTEM_PARAMETER"],
      }),
    ),
    http.get("*/admin/audit-logs", () =>
      HttpResponse.json({ items: [entry], page: 1, size: 20, totalItems: 1, totalPages: 1 }),
    ),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <AuditLogScreen />
    </QueryClientProvider>,
  );
}

describe("AuditLogScreen (ADM-25)", () => {
  it("AT-01 (ADM-25): dòng Đổi tham số ghi tài khoản, thời gian, IP, tham số, 5 → 3", async () => {
    renderScreen();

    const row = (await screen.findByText("Số lần sai mật khẩu tối đa")).closest("tr")!;
    expect(row).toHaveTextContent("quantri@gotogether.vn");
    expect(row).toHaveTextContent("10.0.0.7");
    expect(row).toHaveTextContent("Đổi tham số");
    expect(row).toHaveTextContent(/20\/12\/2026/);

    fireEvent.click(row);
    const detail = await screen.findByRole("dialog");
    expect(detail).toHaveTextContent("Giá trị cũ5");
    expect(detail).toHaveTextContent("Giá trị mới3");
  });

  it("AT-02 (ADM-25): không có thao tác sửa hoặc xóa dòng nhật ký", async () => {
    renderScreen();
    const row = (await screen.findByText("Số lần sai mật khẩu tối đa")).closest("tr")!;

    expect(row.querySelectorAll("button")).toHaveLength(0);
    fireEvent.click(row);
    const detail = await screen.findByRole("dialog");
    for (const name of [/Sửa/, /Xóa/, /Chỉnh/]) {
      expect(screen.queryByRole("button", { name })).not.toBeInTheDocument();
    }
    expect(detail).toBeInTheDocument();
  });
});
