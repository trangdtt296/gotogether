import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { ScheduleScreen } from "./ScheduleScreen";

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/schedule",
}));

const slot = (name: string, mission: object | null = null) => ({
  slot: name,
  mission,
  warning: false,
});
const week = (weekNo: number, extra: object, slots: object[]) => ({
  id: weekNo,
  weekNo,
  startAt: `2099-01-0${weekNo}T00:00:00Z`,
  endAt: `2099-01-0${weekNo}T23:59:59Z`,
  locked: false,
  addOnly: false,
  slots,
  ...extra,
});
const empty = () => [slot("EASY"), slot("MEDIUM"), slot("HARD")];
const mission = { id: 7, code: "HN-0007", title: "Cà phê trứng", difficulty: "EASY", points: 1 };

vi.mock("@/lib/api/client", () => ({
  unwrap: (p: unknown) => p,
  api: {
    GET: (path: string) => {
      const data: Record<string, unknown> = {
        "/admin/cities": [{ id: 1, name: "Hà Nội" }],
        "/admin/schedule/seasons": [{ id: 1, cityId: 1, name: "Mùa 1", status: "RUNNING" }],
        "/admin/schedule": {
          seasonId: 1,
          cityId: 1,
          weeks: [week(1, { locked: true }, empty()), week(2, {}, empty())],
        },
        "/admin/schedule/missions": [mission],
        "/admin/missions/options": {},
      };
      return Promise.resolve(data[path]);
    },
  },
}));

const renderScreen = () =>
  render(
    <QueryClientProvider client={new QueryClient()}>
      <ScheduleScreen />
    </QueryClientProvider>,
  );

describe("ScheduleScreen (ADM-05)", () => {
  it("BR-08: ẩn / hiện tuần đã qua và ghi trạng thái từng tuần", async () => {
    renderScreen();
    const toggle = await screen.findByRole("button", { name: /Ẩn 1 tuần đã qua \(Tuần 1\)/ });

    expect(screen.getAllByText("Không có nhiệm vụ")).toHaveLength(3);
    expect(screen.getByText("0/3 đã xếp")).toBeInTheDocument();

    fireEvent.click(toggle);
    expect(screen.queryByText("Không có nhiệm vụ")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: /Hiện 1 tuần đã qua/ })).toBeInTheDocument();
  });

  it("AC-04: bấm vào tên nhiệm vụ cũng mở chi tiết", async () => {
    renderScreen();
    fireEvent.click(await screen.findByText("Cà phê trứng"));

    expect(await screen.findByRole("dialog")).toHaveTextContent("HN-0007");
  });

  it("BR-08: kéo nhiệm vụ thì chỉ ô nhận được ghi “Thả vào đây”", async () => {
    renderScreen();
    const item = (await screen.findByText("Cà phê trứng")).closest("[draggable]")!;
    await screen.findByRole("button", { name: "Tuần 2, Dễ: trống" });

    fireEvent.dragStart(item, {
      dataTransfer: { setData: vi.fn(), setDragImage: vi.fn() },
    });

    const labels = screen.getAllByText("Thả vào đây");
    expect(labels).toHaveLength(1);
    expect(labels[0]!.closest("button")).toHaveAccessibleName("Tuần 2, Dễ: trống");
  });

  it("Bộ lọc Trạng thái: mặc định Tất cả, nhiệm vụ chưa xếp vẫn hiện", async () => {
    renderScreen();
    const filter = await screen.findByRole("combobox", { name: "Trạng thái" });
    expect(filter).toHaveTextContent("Tất cả");
    await waitFor(() => expect(screen.getByText("Cà phê trứng")).toBeInTheDocument());
  });
});
