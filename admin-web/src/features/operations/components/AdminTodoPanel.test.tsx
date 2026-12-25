import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import type { AdminRole } from "@/lib/auth/permissions";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { AdminTodoPanel } from "./AdminTodoPanel";

const none = {
  todo: { seasonsToFinalize: 0, accountsDue: 0, dataDue: false },
  reports: { userReports: 0, photoRemovals: 0 },
  exports: 0,
  proposals: 0,
};

function renderPanel(role: AdminRole, data: Partial<typeof none> = {}) {
  const { todo, reports, exports, proposals } = { ...none, ...data };
  const called: string[] = [];
  const page = (totalItems: number) => ({ items: [], page: 1, size: 1, totalItems, totalPages: 1 });
  const get = (path: string, body: object) =>
    http.get(`*/admin/${path}`, () => {
      called.push(path);
      return HttpResponse.json(body);
    });
  server.use(
    get("dashboard/todo", todo),
    get("moderation/pending-counts", reports),
    get("data-export-requests", page(exports)),
    get("proposals", page(proposals)),
  );
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}
    >
      <SessionProvider session={{ email: "a@gotogether.vn", role }}>
        <AdminTodoPanel />
      </SessionProvider>
    </QueryClientProvider>,
  );
  return called;
}

const everything = {
  todo: { seasonsToFinalize: 1, accountsDue: 2, dataDue: true },
  reports: { userReports: 3, photoRemovals: 4 },
  exports: 5,
  proposals: 120,
};

describe("AdminTodoPanel (ADM-02 BR-06, QĐ-82)", () => {
  it("AT-03 (ADM-02): Quản trị thấy 1 mùa chờ chốt, 2 tài khoản quá hạn xóa, bấm mở đúng màn", async () => {
    renderPanel("ADMIN", { todo: { seasonsToFinalize: 1, accountsDue: 2, dataDue: false } });

    expect(await screen.findByRole("link", { name: /1 mùa chờ chốt/ })).toHaveAttribute(
      "href",
      "/seasons",
    );
    expect(screen.getByRole("link", { name: /2 tài khoản quá hạn xóa/ })).toHaveAttribute(
      "href",
      "/settings?tab=DUE_DATA",
    );
    expect(screen.getAllByRole("link")).toHaveLength(2);
  });

  it("BR-06 (ADM-02): đủ việc thì xếp báo cáo và yêu cầu dữ liệu lên trước", async () => {
    renderPanel("ADMIN", everything);

    await screen.findByText("Việc cần làm");
    expect(screen.getAllByRole("link").map((a) => a.getAttribute("href"))).toEqual([
      "/moderation",
      "/moderation?queue=PHOTO_REMOVAL",
      "/users?tab=data-requests",
      "/seasons",
      "/settings?tab=DUE_DATA",
      "/proposals",
      "/settings?tab=DUE_DATA",
    ]);
  });

  it("AT-04 (ADM-02): Nội dung chỉ thấy đề xuất, không gọi API của vai trò khác", async () => {
    const called = renderPanel("CONTENT", everything);

    expect(await screen.findByRole("link", { name: /120 đề xuất chờ duyệt/ })).toBeInTheDocument();
    expect(screen.getAllByRole("link")).toHaveLength(1);
    expect(called).toEqual(["proposals"]);
  });

  it("AT-04 (ADM-02): Kiểm duyệt thấy báo cáo, gỡ ảnh, yêu cầu dữ liệu", async () => {
    const called = renderPanel("MODERATOR", everything);

    expect(await screen.findByRole("link", { name: /3 báo cáo chờ xử lý/ })).toBeInTheDocument();
    expect(screen.getAllByRole("link")).toHaveLength(3);
    expect(called).not.toContain("dashboard/todo");
  });

  it("AT-05 (ADM-02): hết việc thì hiện một dòng, không hiện khối cảnh báo", async () => {
    renderPanel("ADMIN");

    expect(await screen.findByText("Không có việc nào cần xử lý")).toBeInTheDocument();
    expect(screen.queryByText("Việc cần làm")).not.toBeInTheDocument();
  });

  it("BR-06 (ADM-02): đếm lỗi thì không báo hết việc, cho đếm lại", async () => {
    renderPanel("ADMIN");
    let calls = 0;
    server.use(
      http.get("*/admin/dashboard/todo", () =>
        ++calls === 1
          ? HttpResponse.json({ status: 500 }, { status: 500 })
          : HttpResponse.json(none.todo),
      ),
    );

    expect(await screen.findByText(/Chưa đếm được việc cần làm/)).toBeInTheDocument();
    expect(screen.queryByText("Không có việc nào cần xử lý")).not.toBeInTheDocument();
    expect(screen.queryByText("Việc cần làm")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Đếm lại" }));
    expect(await screen.findByText("Không có việc nào cần xử lý")).toBeInTheDocument();
  });
});
