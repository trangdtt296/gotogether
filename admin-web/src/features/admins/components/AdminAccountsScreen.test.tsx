import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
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

function renderAs(email: string) {
  render(
    <QueryClientProvider client={new QueryClient()}>
      <SessionProvider session={{ email, role: "ADMIN" }}>
        <AdminAccountsScreen />
      </SessionProvider>
    </QueryClientProvider>,
  );
}

afterEach(() => openUrl("/"));

describe("AdminAccountsScreen (ADM-23)", () => {
  it("AT-02 (ADM-23): chỉ còn 1 Quản trị, bấm khóa thì máy chủ từ chối và hiện popup MSG-A23-03", async () => {
    server.use(
      http.get("*/admin/accounts", () => HttpResponse.json([only])),
      http.post("*/admin/accounts/1/lock", () =>
        HttpResponse.json({ code: "MSG-A23-03" }, { status: 409 }),
      ),
    );
    renderAs("khac@gotogether.vn");

    fireEvent.click(await screen.findByRole("button", { name: "Khóa" }));
    const buttons = await screen.findAllByRole("button", { name: "Khóa" });
    fireEvent.click(buttons[buttons.length - 1]!);

    expect(await screen.findByRole("button", { name: "Đã hiểu" })).toBeInTheDocument();
  });

  it("AT-03 (ADM-23): dòng của người đang đăng nhập không có nút Đổi vai trò, Khóa, Xóa", async () => {
    server.use(http.get("*/admin/accounts", () => HttpResponse.json([only])));
    renderAs("QuanTri@gotogether.vn");

    expect(await screen.findByText("quantri@gotogether.vn (bạn)")).toBeInTheDocument();
    for (const name of ["Đổi vai trò", "Khóa", "Xóa"]) {
      expect(screen.queryByRole("button", { name })).not.toBeInTheDocument();
    }
    expect(screen.getByRole("button", { name: "Xem nhật ký" })).toBeInTheDocument();
  });

  it("AT-04 (ADM-23): xóa Quản trị khác đã kích hoạt thì hỏi xác nhận rồi mới xóa", async () => {
    let deleted = false;
    server.use(
      http.get("*/admin/accounts", () => HttpResponse.json(deleted ? [] : [only])),
      http.delete("*/admin/accounts/1", () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderAs("khac@gotogether.vn");

    fireEvent.click(await screen.findByRole("button", { name: "Xóa" }));
    expect(await screen.findByText(/sẽ bị đăng xuất ngay/)).toBeInTheDocument();
    expect(deleted).toBe(false);
    const buttons = screen.getAllByRole("button", { name: "Xóa" });
    fireEvent.click(buttons[buttons.length - 1]!);

    await waitFor(() =>
      expect(screen.queryByText("quantri@gotogether.vn")).not.toBeInTheDocument(),
    );
    expect(deleted).toBe(true);
  });
});
