import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { DataExportRequests } from "./DataExportRequests";

vi.mock("next/navigation", () => ({ useSearchParams: () => useTestSearchParams() }));

afterEach(() => {
  clearToasts();
  openUrl("/");
});

const row = {
  id: 5,
  userId: 7,
  userCode: "GT-000007",
  username: "minh.anh",
  displayName: "Minh Anh",
  email: "minh.anh@congty.vn",
  requestedAt: "2026-12-10T03:00:00Z",
  dueAt: "2026-12-20T03:00:00Z",
  overdue: true,
  status: "PENDING",
  sentAt: null,
  expiresAt: null,
  senderName: null,
};

function renderTab(send: () => Response) {
  const sent: string[] = [];
  const onOpenUser = vi.fn();
  server.use(
    http.get("*/admin/data-export-requests", () => {
      const items = sent.length > 0 ? [] : [row];
      return HttpResponse.json({
        items,
        page: 1,
        size: 10,
        totalItems: items.length,
        totalPages: 1,
      });
    }),
    http.post("*/admin/data-export-requests/:id/send", ({ params }) => {
      const response = send();
      if (response.ok) sent.push(String(params.id));
      return response;
    }),
  );
  render(
    <Providers>
      <DataExportRequests onOpenUser={onOpenUser} />
    </Providers>,
  );
  return { sent, onOpenUser };
}

const openDialog = async () => {
  fireEvent.click(await screen.findByRole("button", { name: "Tạo tệp và gửi" }));
  return screen.findByRole("dialog", { name: "Gửi bản sao dữ liệu cho minh.anh?" });
};

describe("DataExportRequests (ADM-16)", () => {
  it("AT-03 (ADM-16): gửi link xong thì yêu cầu rời danh sách chờ", async () => {
    const { sent, onOpenUser } = renderTab(() => new HttpResponse(null, { status: 204 }));
    expect(await screen.findByText("Quá hạn")).toBeInTheDocument();
    const dialog = await openDialog();
    expect(dialog).toHaveTextContent("minh.anh@congty.vn");
    fireEvent.click(within(dialog).getByRole("button", { name: "Tạo tệp và gửi" }));
    await waitFor(() => expect(sent).toEqual(["5"]));
    expect(await screen.findByText("Không có yêu cầu nào đang chờ")).toBeInTheDocument();
    expect(onOpenUser).not.toHaveBeenCalled();
  });

  it("AT-04 (ADM-16): không gửi được email thì hiện MSG-A16-07, yêu cầu vẫn chờ", async () => {
    renderTab(() => HttpResponse.json({ code: "MSG-A16-07" }, { status: 502 }));
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Tạo tệp và gửi" }));
    expect(await screen.findByText("Chưa gửi được email")).toBeInTheDocument();
    expect(screen.getByText("Quá hạn")).toBeInTheDocument();
  });

  it("Bộ lọc và trang nằm trên URL", async () => {
    openUrl("/users?tab=data-requests&status=ALL&page=2");
    renderTab(() => new HttpResponse(null, { status: 204 }));
    const status = await screen.findByRole("combobox", { name: "Trạng thái" });
    expect(status).toHaveTextContent("Tất cả");
    fireEvent.keyDown(status, { key: "Enter" });
    fireEvent.keyDown(await screen.findByRole("option", { name: "Chờ gửi" }), { key: "Enter" });
    await waitFor(() => expect(window.location.search).toBe("?tab=data-requests"));
  });
});
