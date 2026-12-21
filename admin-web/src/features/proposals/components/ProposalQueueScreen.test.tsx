import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { ProposalQueueScreen } from "./ProposalQueueScreen";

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
  usePathname: () => "/proposals",
  useSearchParams: () => new URLSearchParams(),
}));

describe("ProposalQueueScreen (ADM-06)", () => {
  it("AT-01 (ADM-06): đề xuất vừa được gửi lại hiện ở trạng thái Đã gửi, số lần gửi lại tăng 1", async () => {
    server.use(
      http.get("*/admin/cities", () => HttpResponse.json([{ id: 1, name: "Hà Nội" }])),
      http.get("*/admin/proposals", () =>
        HttpResponse.json({
          items: [
            {
              id: 5,
              title: "Cà phê sách",
              cityName: "Hà Nội",
              senderName: "Minh Anh",
              sentAt: "2026-12-20T03:00:00Z",
              status: "SUBMITTED",
              resubmitCount: 1,
            },
          ],
          page: 1,
          size: 20,
          totalItems: 1,
          totalPages: 1,
        }),
      ),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <ProposalQueueScreen />
      </QueryClientProvider>,
    );

    expect(await screen.findByText("Cà phê sách")).toBeInTheDocument();
    expect(screen.getAllByText("Đã gửi").length).toBeGreaterThan(0);
    const row = screen.getByText("Cà phê sách").closest("tr")!;
    expect(row).toHaveTextContent("1");
    expect(row).toHaveTextContent("Minh Anh");
  });
});
