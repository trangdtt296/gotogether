import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { AdminAccountsScreen } from "./AdminAccountsScreen";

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
  usePathname: () => "/admins",
  useSearchParams: () => useTestSearchParams(),
}));

const only = {
  id: 1,
  email: "quantri@gotogether.vn",
  fullName: "Quản Trị",
  role: "ADMIN",
  status: "ACTIVE",
  lastLoginAt: null,
};

afterEach(() => openUrl("/"));

describe("AdminAccountsScreen (ADM-23)", () => {
  it("AT-02 (ADM-23): chỉ còn 1 Quản trị, bấm khóa thì máy chủ từ chối và hiện popup MSG-A23-03", async () => {
    server.use(
      http.get("*/admin/accounts", () => HttpResponse.json([only])),
      http.post("*/admin/accounts/1/lock", () =>
        HttpResponse.json({ code: "MSG-A23-03" }, { status: 409 }),
      ),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <SessionProvider session={{ email: "khac@gotogether.vn", role: "ADMIN" }}>
          <AdminAccountsScreen />
        </SessionProvider>
      </QueryClientProvider>,
    );

    fireEvent.click(await screen.findByRole("button", { name: "Khóa" }));
    const buttons = await screen.findAllByRole("button", { name: "Khóa" });
    fireEvent.click(buttons[buttons.length - 1]!);

    expect(await screen.findByRole("button", { name: "Đã hiểu" })).toBeInTheDocument();
  });
});
