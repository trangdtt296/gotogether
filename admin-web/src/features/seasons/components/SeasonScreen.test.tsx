import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { toast } from "@/components/ui";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { SeasonScreen } from "./SeasonScreen";

vi.mock("@/components/ui", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/ui")>()),
  toast: vi.fn(),
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/seasons",
  useSearchParams: () => useTestSearchParams(),
}));
vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);

const base = {
  cityId: 1,
  cityName: "Hà Nội",
  weeks: 4,
  shortestWeeks: 4,
  status: "ENDED",
  startDateEditable: false,
};
const waiting = {
  ...base,
  id: 11,
  name: "Mùa 1",
  startDate: "2026-11-01",
  endDate: "2026-11-28",
  finalizable: true,
};
const justEnded = {
  ...base,
  id: 12,
  name: "Mùa 2",
  startDate: "2026-11-24",
  endDate: "2026-12-21",
  finalizable: false,
};

function renderScreen() {
  server.use(
    http.get("*/admin/seasons", () => HttpResponse.json([waiting, justEnded])),
    http.get("*/admin/seasons/defaults", () =>
      HttpResponse.json({ weeks: 12, minWeeks: 4, maxWeeks: 52 }),
    ),
    http.get("*/admin/cities", () => HttpResponse.json([{ id: 1, name: "Hà Nội" }])),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <SessionProvider session={{ email: "a@gotogether.vn", role: "ADMIN" }}>
        <SeasonScreen />
      </SessionProvider>
    </QueryClientProvider>,
  );
}

const rowOf = async (name: string) =>
  (await screen.findByText(name)).closest("tr") as HTMLTableRowElement;

afterEach(() => openUrl("/"));

describe("SeasonScreen – chốt mùa (ADM-19, QĐ-82)", () => {
  it("AT-04 (ADM-19): mùa kết thúc đủ 1 ngày có nhãn Chờ chốt và nút Chốt mùa, mùa vừa kết thúc thì không", async () => {
    renderScreen();

    const first = await rowOf("Mùa 1");
    expect(within(first).getByText("Chờ chốt")).toBeInTheDocument();
    expect(within(first).getByRole("button", { name: "Chốt mùa" })).toBeInTheDocument();
    const second = await rowOf("Mùa 2");
    expect(within(second).queryByText("Chờ chốt")).not.toBeInTheDocument();
    expect(within(second).queryByRole("button", { name: "Chốt mùa" })).not.toBeInTheDocument();
  });

  it("AT-05 (ADM-19): bấm Chốt mùa, xác nhận MSG-A19-15 thì gọi API và hiện MSG-A19-16", async () => {
    let finalized = 0;
    server.use(
      http.post("*/admin/seasons/:id/finalize", ({ params }) => {
        finalized = Number(params.id);
        return HttpResponse.json({
          ...waiting,
          finalizable: false,
          finalizedAt: "2026-12-22T03:00:00Z",
        });
      }),
    );
    renderScreen();

    fireEvent.click(within(await rowOf("Mùa 1")).getByRole("button", { name: "Chốt mùa" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Chốt Mùa 1 (Hà Nội)?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Chốt mùa" }));

    await waitFor(() => expect(finalized).toBe(11));
    await waitFor(() =>
      expect(toast).toHaveBeenCalledWith({
        tone: "success",
        title: "Đã chốt Mùa 1 (Hà Nội) và mở poster cuối mùa.",
      }),
    );
  });

  it("AT-06 (ADM-19): máy chủ từ chối (đã chốt hoặc chưa đủ 1 ngày) thì hiện MSG-A19-17", async () => {
    server.use(
      http.post("*/admin/seasons/:id/finalize", () =>
        HttpResponse.json({ code: "MSG-A19-17", status: 409 }, { status: 409 }),
      ),
    );
    renderScreen();

    fireEvent.click(within(await rowOf("Mùa 1")).getByRole("button", { name: "Chốt mùa" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Chốt mùa" }));

    await waitFor(() =>
      expect(toast).toHaveBeenCalledWith({
        tone: "danger",
        title: "Chưa chốt được Mùa 1 (Hà Nội): mùa chưa kết thúc đủ 1 ngày hoặc đã được chốt.",
      }),
    );
  });
});
