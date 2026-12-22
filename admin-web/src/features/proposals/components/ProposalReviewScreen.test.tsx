import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { ProposalReviewScreen } from "./ProposalReviewScreen";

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
  usePathname: () => "/proposals/5",
}));
vi.mock("next/dynamic", () => ({ default: () => () => <div data-testid="map" /> }));

const proposal = {
  id: 5,
  title: "Cà phê sách",
  description: "Quán cà phê có sách",
  cityName: "Hà Nội",
  free: true,
  difficulty: "EASY",
  senderName: "Minh Anh",
  sentAt: "2026-12-20T03:00:00Z",
  status: "SUBMITTED",
  resubmitCount: 0,
  viewerName: null,
};

describe("ProposalReviewScreen (ADM-07)", () => {
  it("AT-02 (ADM-07): chọn Từ chối, ghi chú trống, bấm Xác nhận thì hiện MSG-A07-01 và không lưu", async () => {
    let decided = false;
    server.use(
      http.post("*/admin/proposals/5/review", () => HttpResponse.json(proposal)),
      http.delete("*/admin/proposals/5/review", () => new HttpResponse(null, { status: 204 })),
      http.post("*/admin/proposals/5/decision", () => {
        decided = true;
        return HttpResponse.json({});
      }),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <ProposalReviewScreen id={5} />
      </QueryClientProvider>,
    );

    fireEvent.click(await screen.findByRole("radio", { name: "Từ chối" }));
    fireEvent.click(screen.getByRole("button", { name: /Xác nhận/ }));

    expect(
      await screen.findByText("Bạn nhập ghi chú cho người gửi (10–300 ký tự)."),
    ).toBeInTheDocument();
    expect(decided).toBe(false);
  });
});
