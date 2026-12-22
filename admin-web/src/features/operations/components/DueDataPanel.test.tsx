import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { toast } from "@/components/ui";
import { server } from "@/test/msw/server";
import { DueDataPanel } from "./DueDataPanel";

vi.mock("@/components/ui", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/ui")>()),
  toast: vi.fn(),
}));

const due = { accounts: 1, logs: 120, checkinLocations: 45, notifications: 800, lastRunAt: null };
const none = { accounts: 0, logs: 0, checkinLocations: 0, notifications: 0, lastRunAt: null };

function renderPanel(data: typeof due) {
  render(
    <QueryClientProvider client={new QueryClient()}>
      <DueDataPanel />
    </QueryClientProvider>,
  );
  server.use(http.get("*/admin/due-data", () => HttpResponse.json(data)));
}

describe("DueDataPanel (ADM-22, QĐ-82)", () => {
  it("AT-03 (ADM-22): bấm Dọn dữ liệu, xác nhận MSG-A22-09 thì gọi API và hiện MSG-A22-10", async () => {
    let cleaned = false;
    server.use(
      http.post("*/admin/due-data/clean", () => {
        cleaned = true;
        return HttpResponse.json({ ...due, lastRunAt: "2026-12-22T03:00:00Z" });
      }),
    );
    renderPanel(due);

    fireEvent.click(await screen.findByRole("button", { name: "Dọn dữ liệu" }));
    // MSG-A22-09 điền đủ 4 số
    expect(
      await screen.findByText(/Xóa vĩnh viễn 1 tài khoản .*120 nhật ký.*45 tọa độ.*800 thông báo/),
    ).toBeInTheDocument();
    const buttons = screen.getAllByRole("button", { name: "Dọn dữ liệu" });
    fireEvent.click(buttons[buttons.length - 1] as HTMLElement);

    await waitFor(() => expect(cleaned).toBe(true));
    await waitFor(() =>
      expect(toast).toHaveBeenCalledWith({
        tone: "success",
        title: "Đã dọn: 1 tài khoản, 120 nhật ký, 45 tọa độ, 800 thông báo.",
      }),
    );
  });

  it("AT-04 (ADM-22): không có dữ liệu đến hạn thì nút mờ và hiện Không có dữ liệu đến hạn", async () => {
    renderPanel(none);

    expect(await screen.findByText(/Không có dữ liệu đến hạn/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Dọn dữ liệu" })).toBeDisabled();
  });
});
