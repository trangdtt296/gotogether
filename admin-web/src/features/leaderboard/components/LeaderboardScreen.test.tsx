import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { LeaderboardScreen } from "./LeaderboardScreen";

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
  usePathname: () => "/leaderboard",
  useSearchParams: () => new URLSearchParams(),
}));

function renderScreen(running: boolean) {
  server.use(
    http.get("*/admin/leaderboard", () =>
      HttpResponse.json({
        cityId: 1,
        cities: [{ id: 1, name: "Hà Nội" }],
        seasonId: 5,
        seasons: [{ id: 5, name: "Mùa 1", running }],
        settling: false,
        items: [
          { rank: 1, groupId: 11, name: "Nhóm A", points: 90, members: [] },
          {
            rank: 2,
            groupId: 12,
            name: "Nhóm B",
            points: 80,
            members: [
              { name: "Lan", leader: true },
              { name: "Minh", leader: false },
            ],
          },
          { rank: 3, groupId: 13, name: "Nhóm C", points: 80, members: [] },
        ],
        page: 1,
        size: 20,
        totalItems: 3,
        totalPages: 1,
      }),
    ),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <LeaderboardScreen />
    </QueryClientProvider>,
  );
}

describe("LeaderboardScreen (ADM-27)", () => {
  it("AT-01 (ADM-27): hiện đủ 3 nhóm theo thứ tự máy chủ trả, nhóm bằng điểm đạt sớm hơn đứng trước", async () => {
    renderScreen(true);

    await screen.findByText("Nhóm A");
    expect(screen.getByText("Số nhóm đã chơi:").parentElement).toHaveTextContent("3");
    const names = screen.getAllByRole("button", { name: /^Nhóm [ABC]$/ }).map((b) => b.textContent);
    expect(names).toEqual(["Nhóm A", "Nhóm B", "Nhóm C"]);
  });

  it("AT-03 (ADM-27): mùa đã chốt, bấm dòng nhóm thì hiện thành viên và trưởng nhóm, hạng và điểm giữ nguyên", async () => {
    renderScreen(false);

    expect(await screen.findByText("Đã kết thúc")).toBeInTheDocument();
    fireEvent.click(await screen.findByRole("button", { name: "Nhóm B" }));

    const members = await screen.findByRole("list", { name: "Thành viên nhóm Nhóm B" });
    expect(within(members).getByText("Lan")).toBeInTheDocument();
    expect(within(members).getByText("Minh")).toBeInTheDocument();
    expect(within(members).getByText("Trưởng nhóm")).toBeInTheDocument();
    expect(screen.getByText("#2")).toBeInTheDocument();
  });
});
