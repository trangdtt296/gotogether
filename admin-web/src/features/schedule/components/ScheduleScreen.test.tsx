import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { checkPlacement } from "@/features/schedule/draft";
import { rejectMessage } from "@/features/schedule/messages";
import type { ScheduleGrid, ScheduleMission } from "@/features/schedule/types";
import { SessionProvider } from "@/lib/auth/session-context";
import type { AdminRole } from "@/lib/auth/permissions";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { ScheduleScreen } from "./ScheduleScreen";

const push = vi.hoisted(() => vi.fn());
/** Dữ liệu trả thay mặc định cho từng test (vd chưa có thành phố); Error thì API báo lỗi. */
const overrides = vi.hoisted(() => ({ current: {} as Record<string, unknown> }));

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push, replace: vi.fn() }),
  usePathname: () => "/schedule",
  useSearchParams: () => useTestSearchParams(),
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
        ...overrides.current,
      };
      const value = data[path];
      return value instanceof Error ? Promise.reject(value) : Promise.resolve(value);
    },
  },
}));

const renderScreen = (role: AdminRole = "ADMIN") =>
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}
    >
      <SessionProvider session={{ email: "admin@gotogether.vn", role }}>
        <ScheduleScreen />
      </SessionProvider>
    </QueryClientProvider>,
  );

const openSelect = (name: string) =>
  fireEvent.keyDown(screen.getByRole("combobox", { name }), { key: "Enter" });

beforeEach(() => {
  overrides.current = {};
  push.mockClear();
});

afterEach(() => openUrl("/"));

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

  it("AT-03 (ADM-05): nhiệm vụ đã phát hành tuần 2 thì không kéo vào tuần 7 được, lý do là MSG-A05-03", async () => {
    const grid = {
      seasonId: 1,
      cityId: 1,
      weeks: [
        week(2, { locked: true }, [slot("EASY", mission), slot("MEDIUM"), slot("HARD")]),
        week(7, {}, empty()),
      ],
    } as ScheduleGrid;
    overrides.current = { "/admin/schedule": grid };
    renderScreen();

    // Cả ô của tuần 2 lẫn dòng ở danh sách bên phải đều không kéo được
    await waitFor(() => expect(screen.getAllByText("Cà phê trứng")).toHaveLength(2));
    for (const el of screen.getAllByText("Cà phê trứng")) {
      expect(el.closest("[draggable]")).toHaveAttribute("draggable", "false");
    }

    const target = { week: grid.weeks[1]!, slot: "EASY" as const };
    const check = checkPlacement(grid, {}, target, mission as ScheduleMission);
    expect(check).toEqual({ ok: false, reason: "duplicate", weekNo: 2 });
    expect(rejectMessage(check as Exclude<typeof check, { ok: true }>)).toBe(
      "Nhiệm vụ đã được xếp ở tuần 2 của mùa này.",
    );
  });

  it("Bộ lọc Trạng thái: mặc định Tất cả, nhiệm vụ chưa xếp vẫn hiện", async () => {
    renderScreen();
    const filter = await screen.findByRole("combobox", { name: "Trạng thái" });
    expect(filter).toHaveTextContent("Tất cả");
    await waitFor(() => expect(screen.getByText("Cà phê trứng")).toBeInTheDocument());
  });

  it("Chưa có thành phố: báo rõ, ô chọn có chữ gợi ý và mở ra không trắng", async () => {
    overrides.current = { "/admin/cities": [], "/admin/schedule/seasons": [] };
    renderScreen();

    expect(await screen.findByText("Chưa có thành phố nào")).toBeInTheDocument();
    expect(screen.queryByRole("region", { name: "Lưới tuần" })).not.toBeInTheDocument();
    expect(screen.getByRole("combobox", { name: "Thành phố" })).toHaveTextContent("Chọn thành phố");
    expect(screen.getByRole("combobox", { name: "Mùa" })).toHaveTextContent("Chọn mùa");

    fireEvent.click(screen.getByRole("button", { name: "Mở Danh mục thành phố" }));
    expect(push).toHaveBeenCalledWith("/catalog/cities");

    openSelect("Mùa");
    expect(await screen.findByRole("option", { name: "Chọn thành phố trước" })).toHaveAttribute(
      "aria-disabled",
      "true",
    );
  });

  it("Thành phố chưa có mùa: báo rõ và dẫn tới Mùa chơi", async () => {
    overrides.current = { "/admin/schedule/seasons": [] };
    renderScreen();

    expect(await screen.findByText("Hà Nội chưa có mùa để xếp lịch")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Mở Mùa chơi" }));
    expect(push).toHaveBeenCalledWith("/seasons");
  });

  it("Vai trò Nội dung không tạo được thành phố nên không có nút, chỉ nhắc nhờ Quản trị viên", async () => {
    overrides.current = { "/admin/cities": [], "/admin/schedule/seasons": [] };
    renderScreen("CONTENT");

    expect(await screen.findByText(/Nhờ Quản trị viên thêm thành phố/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Mở Danh mục thành phố" })).not.toBeInTheDocument();
  });

  it("Không tải được thành phố: báo lỗi và cho tải lại, không báo nhầm là chưa có", async () => {
    overrides.current = { "/admin/cities": new Error("500") };
    renderScreen();

    expect(await screen.findByRole("button", { name: "Thử lại" })).toBeInTheDocument();
    expect(screen.queryByText("Chưa có thành phố nào")).not.toBeInTheDocument();
  });

  it("Thành phố, mùa, bộ lọc nằm trên URL: mở link có sẵn thì hiện đúng, đổi thì URL đổi theo", async () => {
    overrides.current = {
      "/admin/cities": [
        { id: 1, name: "Hà Nội" },
        { id: 2, name: "Đà Nẵng" },
      ],
      "/admin/schedule/seasons": [
        { id: 1, cityId: 1, name: "Mùa 1", status: "RUNNING" },
        { id: 2, cityId: 2, name: "Mùa biển", status: "RUNNING" },
        { id: 3, cityId: 2, name: "Mùa pháo hoa", status: "UPCOMING" },
      ],
    };
    openUrl("/schedule?cityId=2&seasonId=3&q=cafe&difficulty=EASY&placement=unplaced");
    renderScreen();
    await waitFor(() =>
      expect(screen.getByRole("combobox", { name: "Mùa" })).toHaveTextContent("Mùa pháo hoa"),
    );
    expect(screen.getByRole("combobox", { name: "Thành phố" })).toHaveTextContent("Đà Nẵng");
    expect(await screen.findByLabelText("Tìm")).toHaveValue("cafe");
    expect(screen.getByRole("combobox", { name: "Trạng thái" })).toHaveTextContent("Chưa xếp");

    // Đổi thành phố thì bỏ mùa của thành phố cũ
    openSelect("Thành phố");
    fireEvent.keyDown(await screen.findByRole("option", { name: "Hà Nội" }), { key: "Enter" });
    await waitFor(() =>
      expect(window.location.search).toBe("?cityId=1&q=cafe&difficulty=EASY&placement=unplaced"),
    );
    fireEvent.change(screen.getByLabelText("Tìm"), { target: { value: "" } });
    await waitFor(() => expect(window.location.search).not.toContain("q="));
  });

  it("Thành phố, mùa lạ trên URL thì về mặc định", async () => {
    openUrl("/schedule?cityId=99&seasonId=99");
    renderScreen();
    await waitFor(() =>
      expect(screen.getByRole("combobox", { name: "Mùa" })).toHaveTextContent("Mùa 1"),
    );
  });
});
