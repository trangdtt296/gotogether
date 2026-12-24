import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { DataExportDownload } from "./DataExportDownload";

const push = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

const renderPage = () => {
  window.location.hash = "#ma-tai";
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { mutations: { retry: false } } })}
    >
      <DataExportDownload />
    </QueryClientProvider>,
  );
};

describe("DataExportDownload (ADM-24)", () => {
  afterEach(() => vi.restoreAllMocks());

  it("AT-05 (ADM-24): bấm Tải tệp thì gửi mã trong link và lưu tệp HTML", async () => {
    const click = vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(() => {});
    URL.createObjectURL = vi.fn(() => "blob:x");
    URL.revokeObjectURL = vi.fn();
    server.use(
      http.post("*/api/public/data-export/file", async ({ request }) => {
        expect(await request.json()).toEqual({ token: "ma-tai" });
        return HttpResponse.html("<html></html>");
      }),
    );
    renderPage();
    fireEvent.click(screen.getByRole("button", { name: "Tải tệp" }));
    expect(await screen.findByText("gotogether-data.html")).toBeInTheDocument();
    expect(click).toHaveBeenCalledOnce();
  });

  it("AT-06 (ADM-24): link hết hạn thì hiện MSG-A24-08, bấm Gửi yêu cầu mới", async () => {
    server.use(
      http.post("*/api/public/data-export/file", () =>
        HttpResponse.json({ code: "MSG-A24-08" }, { status: 410 }),
      ),
    );
    renderPage();
    fireEvent.click(screen.getByRole("button", { name: "Tải tệp" }));
    expect(await screen.findByText("Link không còn dùng được")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Gửi yêu cầu mới" }));
    expect(push).toHaveBeenCalledWith("/delete-account?request=data");
  });
});
