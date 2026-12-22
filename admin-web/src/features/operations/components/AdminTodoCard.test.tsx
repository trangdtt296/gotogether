import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { AdminTodoCard } from "./AdminTodoCard";

function renderCard(role: "ADMIN" | "CONTENT", todo: object) {
  let called = false;
  server.use(
    http.get("*/admin/dashboard/todo", () => {
      called = true;
      return HttpResponse.json(todo);
    }),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <SessionProvider session={{ email: "a@gotogether.vn", role }}>
        <AdminTodoCard />
      </SessionProvider>
    </QueryClientProvider>,
  );
  return () => called;
}

describe("AdminTodoCard (ADM-02, QĐ-82)", () => {
  it("AT-03 (ADM-02): Quản trị thấy 1 mùa chờ chốt, 2 tài khoản quá hạn xóa, bấm mở đúng màn", async () => {
    renderCard("ADMIN", { seasonsToFinalize: 1, accountsDue: 2, dataDue: false });

    expect(await screen.findByRole("link", { name: "1 mùa chờ chốt" })).toHaveAttribute(
      "href",
      "/seasons",
    );
    expect(screen.getByRole("link", { name: "2 tài khoản quá hạn xóa" })).toHaveAttribute(
      "href",
      "/settings?tab=DUE_DATA",
    );
    expect(screen.queryByText("Có dữ liệu quá thời hạn lưu")).not.toBeInTheDocument();
  });

  it("AT-03 (ADM-02): vai trò Nội dung không thấy ô và không gọi API", () => {
    const called = renderCard("CONTENT", { seasonsToFinalize: 1, accountsDue: 2, dataDue: true });

    expect(screen.queryByText("Việc cần làm")).not.toBeInTheDocument();
    expect(called()).toBe(false);
  });

  it("BR-06 (ADM-02): không có việc thì ẩn ô", async () => {
    const called = renderCard("ADMIN", { seasonsToFinalize: 0, accountsDue: 0, dataDue: false });

    await vi.waitFor(() => expect(called()).toBe(true));
    expect(screen.queryByText("Việc cần làm")).not.toBeInTheDocument();
  });
});
