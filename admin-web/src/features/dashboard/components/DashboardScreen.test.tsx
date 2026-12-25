import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import type { Dashboard } from "@/features/dashboard/format";
import type { AdminRole } from "@/lib/auth/permissions";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { DashboardScreen } from "./DashboardScreen";

afterEach(clearToasts);

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
let url = "";
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/dashboard",
  useSearchParams: () => new URLSearchParams(url),
}));

const base: Dashboard = {
  cityId: 1,
  cities: [{ id: 1, name: "Hà Nội" }],
  seasonId: 5,
  seasons: [{ id: 5, name: "Mùa 2", running: true }],
  month: "2026-12",
  months: ["2026-12", "2026-11"],
  targetPercent: 40,
  trend: [
    { month: "2026-11", activeGroups: 40, achievedGroups: 14, ratePercent: 35, reached: false },
    { month: "2026-12", activeGroups: 50, achievedGroups: 21, ratePercent: 42, reached: true },
  ],
  weeks: [
    { startDate: "2026-11-30", endDate: "2026-12-06", groups: 20 },
    { startDate: "2026-12-07", endDate: "2026-12-13", groups: 26 },
  ],
  previousWeekGroups: 20,
  completions: 1208,
  previousCompletions: 1100,
  attemptedMissions: 80,
  completedMissions: 60,
  newUsers: 12,
  previousNewUsers: null,
  ages: [{ label: "19–22", male: 40, female: null, other: 0 }],
  calculatedAt: "2026-12-24T02:00:00Z",
};

function renderScreen(data: Partial<Dashboard> = {}, role: AdminRole = "ADMIN") {
  const queries: string[] = [];
  server.use(
    http.get("*/admin/dashboard", ({ request }) => {
      queries.push(new URL(request.url).search);
      return HttpResponse.json({ ...base, ...data });
    }),
    http.get("*/admin/dashboard/todo", () =>
      HttpResponse.json({ seasonsToFinalize: 1, accountsDue: 2, dataDue: false }),
    ),
  );
  renderOnly(role);
  return queries;
}

function renderOnly(role: AdminRole = "ADMIN") {
  const page = { items: [], page: 1, size: 1, totalItems: 0, totalPages: 0 };
  server.use(
    http.get("*/admin/moderation/pending-counts", () =>
      HttpResponse.json({ userReports: 0, photoRemovals: 0 }),
    ),
    http.get("*/admin/data-export-requests", () => HttpResponse.json(page)),
    http.get("*/admin/proposals", () => HttpResponse.json(page)),
  );
  render(
    <Providers>
      <SessionProvider session={{ email: "a@gotogether.vn", role }}>
        <DashboardScreen />
      </SessionProvider>
    </Providers>,
  );
}

describe("DashboardScreen (ADM-02)", () => {
  beforeEach(() => {
    url = "";
  });

  it("AT-01 (ADM-02): 21 / 50 nhóm thì thẻ chính hiện 42,0% và đạt ngưỡng", async () => {
    url = "cityId=1&month=2026-12";
    const queries = renderScreen();

    expect(await screen.findByText("42,0%", { selector: "p" })).toBeInTheDocument();
    expect(screen.getByText("Đạt ngưỡng")).toBeInTheDocument();
    expect(screen.getByText("21 / 50 nhóm")).toBeInTheDocument();
    expect(screen.getByText(/Tăng 7 điểm so với tháng trước/)).toBeInTheDocument();
    expect(screen.getByText("Vượt ngưỡng 1 nhóm.")).toBeInTheDocument();
    expect(queries[0]).toBe("?cityId=1&month=2026-12");
  });

  it("BR-01 (ADM-02): dưới ngưỡng thì ghi rõ chưa đạt và còn thiếu mấy nhóm", async () => {
    renderScreen({
      trend: [
        { month: "2026-12", activeGroups: 50, achievedGroups: 10, ratePercent: 20, reached: false },
      ],
    });
    expect(await screen.findByText("Chưa đạt ngưỡng")).toBeInTheDocument();
    expect(screen.getByText("Cần thêm 10 nhóm có từ 2 lượt để đạt ngưỡng.")).toBeInTheDocument();
  });

  it("AT-06 (ADM-02): dưới 10 nhóm hoạt động thì chưa kết luận đạt hay chưa đạt", async () => {
    renderScreen({
      trend: [
        { month: "2026-12", activeGroups: 9, achievedGroups: 1, ratePercent: 11.1, reached: false },
      ],
    });
    expect(await screen.findByText("Chưa đủ nhóm để đánh giá")).toBeInTheDocument();
    expect(screen.queryByText("Chưa đạt ngưỡng")).not.toBeInTheDocument();
  });

  it("STT 2 (ADM-02): số theo tháng luôn hiện, bỏ các tháng trống ở đầu", async () => {
    renderScreen({
      trend: [
        { month: "2026-10", activeGroups: 0, achievedGroups: 0, reached: false },
        ...base.trend,
      ],
    });
    const table = await screen.findByRole("table", { name: "Theo tháng" });
    expect(within(table).getAllByRole("rowheader")).toHaveLength(2);
  });

  it("STT 3 (ADM-02): có số kỳ trước thì hiện để đối chiếu, không có thì bỏ", async () => {
    renderScreen();
    expect(await screen.findByRole("link", { name: /Lượt hoàn thành/ })).toHaveTextContent(
      "Tháng trước: 1.100",
    );
    expect(screen.getByRole("link", { name: /Nhóm hoạt động/ })).toHaveTextContent(
      "Tuần trước: 20",
    );
    expect(screen.getByRole("link", { name: /Người dùng mới/ })).not.toHaveTextContent(
      "Tháng trước",
    );
  });

  it("AT-03 (ADM-02): Quản trị thấy Việc cần làm; Nội dung không thấy và không xuất được Excel", async () => {
    renderScreen();
    expect(await screen.findByRole("link", { name: /1 mùa chờ chốt/ })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Xuất Excel" })).toBeInTheDocument();
  });

  it("AT-03 (ADM-02): vai trò Nội dung chỉ xem, thẻ chỉ bấm được khi vào được màn đó", async () => {
    renderScreen({}, "CONTENT");
    expect(await screen.findByText("Lượt hoàn thành")).toBeInTheDocument();
    expect(screen.queryByText("Việc cần làm")).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Xuất Excel" })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Tỷ lệ hoàn thành nhiệm vụ/ })).toHaveAttribute(
      "href",
      "/missions",
    );
    expect(screen.queryByRole("link", { name: /Người dùng mới/ })).not.toBeInTheDocument();
  });

  it("AC-02 (ADM-02): bấm thẻ mở màn liên quan", async () => {
    renderScreen();
    expect(await screen.findByRole("link", { name: /Nhóm hoạt động/ })).toHaveAttribute(
      "href",
      "/groups",
    );
    expect(screen.getByRole("link", { name: /Lượt hoàn thành/ })).toHaveAttribute(
      "href",
      "/leaderboard?cityId=1&seasonId=5",
    );
  });

  it("BR-03 (ADM-02): ô dưới 5 người không hiện số thật", async () => {
    renderScreen();
    const row = (await screen.findByRole("rowheader", { name: "19–22" })).closest("tr")!;
    const cells = within(row).getAllByRole("cell");
    expect(cells.map((c) => c.textContent)).toEqual(["40", "Dưới 5", "0"]);
  });

  it("AC-01 (ADM-02): chưa chọn thành phố thì khóa ô Mùa", async () => {
    renderScreen({ cityId: null, seasonId: null, seasons: [] });
    await screen.findByText("Đạt ngưỡng");
    expect(screen.getByRole("combobox", { name: "Mùa" })).toBeDisabled();
  });

  it("E1 (ADM-02): chưa có lượt nào thì hiện MSG-A02-01, không hiện 0%", async () => {
    renderScreen({
      trend: [{ month: "2026-12", activeGroups: 0, achievedGroups: 0, reached: false }],
      weeks: [{ startDate: "2026-11-30", endDate: "2026-12-06", groups: 0 }],
      completions: 0,
      attemptedMissions: 0,
      completedMissions: 0,
      ages: [],
    });
    expect((await screen.findAllByText("Chưa có dữ liệu cho bộ lọc này.")).length).toBe(5);
    expect(screen.queryByText("0,0%")).not.toBeInTheDocument();
  });

  it.each([
    ["mất mạng thì hiện MSG-A02-02", () => HttpResponse.error(), "Mất kết nối"],
    [
      "máy chủ lỗi thì hiện MSG-A02-03",
      () => HttpResponse.json({ status: 500 }, { status: 500 }),
      "Hệ thống đang bận",
    ],
  ])("E2 (ADM-02): %s, bấm Thử lại thì tải lại", async (_name, respond, title) => {
    let down = true;
    server.use(
      http.get("*/admin/dashboard/todo", () => HttpResponse.json({})),
      http.get("*/admin/dashboard", () => (down ? respond() : HttpResponse.json(base))),
    );
    renderOnly();
    // Lỗi 5xx tự thử lại 1 lần rồi mới báo
    const toast = (await screen.findByText(title, {}, { timeout: 3000 })).closest("li")!;
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.getByText("Chưa tải được dữ liệu")).toBeInTheDocument();
    down = false;
    fireEvent.click(within(toast).getByRole("button", { name: "Thử lại" }));
    expect(await screen.findByText("Đạt ngưỡng")).toBeInTheDocument();
    expect(screen.queryByText(title)).not.toBeInTheDocument();
    expect(screen.queryByText("Chưa tải được dữ liệu")).not.toBeInTheDocument();
  });

  it("AC-03 (ADM-02): xuất Excel theo bộ lọc đang xem", async () => {
    url = "cityId=1";
    let exported = "";
    const createObjectURL = vi.fn(() => "blob:x");
    vi.stubGlobal("URL", Object.assign(URL, { createObjectURL, revokeObjectURL: vi.fn() }));
    renderScreen();
    server.use(
      http.get("*/admin/dashboard/export", ({ request }) => {
        exported = new URL(request.url).search;
        return new HttpResponse("x");
      }),
    );
    await screen.findByText("Đạt ngưỡng");
    fireEvent.click(screen.getByRole("button", { name: "Xuất Excel" }));
    await waitFor(() => expect(createObjectURL).toHaveBeenCalled());
    expect(exported).toBe("?cityId=1");
  });
});
