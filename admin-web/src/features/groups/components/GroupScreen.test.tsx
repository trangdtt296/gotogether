import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { GroupScreen } from "./GroupScreen";

afterEach(clearToasts);

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
const push = vi.fn();
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push, replace: vi.fn() }),
  usePathname: () => "/groups",
  useSearchParams: () => useTestSearchParams(),
}));

const row = {
  id: 5,
  name: "Đi Đâu Đó",
  inviteCode: "K7Q2MX",
  cityName: "Hà Nội",
  leaderName: "Minh Anh",
  memberCount: 2,
  createdAt: "2026-09-12T03:00:00Z",
  status: "ACTIVE",
};
const detail = {
  id: 5,
  name: "Đi Đâu Đó",
  inviteCode: "K7Q2MX",
  cityName: "Hà Nội",
  avatarUrl: "https://img.test/a.jpg" as string | null,
  avatarHidden: false,
  createdAt: "2026-09-12T03:00:00Z",
  status: "ACTIVE",
  dissolvedAt: null as string | null,
  maxMembers: 10,
  pendingRequestCount: 1,
  seasonPoints: 18,
  seasonRank: 7 as number | null,
  completionCount: 9,
  stampCount: 30,
  members: [
    {
      userId: 7,
      username: "minh.anh",
      displayName: "Minh Anh",
      leader: true,
      joinedAt: "2026-09-12T03:00:00Z",
      completionCount: 9,
      accountDeleted: false,
    },
    {
      userId: 8,
      username: null,
      displayName: null,
      leader: false,
      joinedAt: "2026-09-13T03:00:00Z",
      completionCount: 4,
      accountDeleted: true,
    },
  ],
  finalRanks: [] as object[],
};

function renderScreen({
  search = "id=5",
  found = [row],
  group = detail,
  respond,
}: {
  search?: string;
  found?: object[];
  group?: object;
  respond?: () => Response;
} = {}) {
  openUrl(`/groups?${search}`);
  push.mockClear();
  const sent: { path: string; body: unknown }[] = [];
  const page = (items: object[]) =>
    HttpResponse.json({
      items,
      page: 1,
      size: 10,
      totalItems: items.length,
      totalPages: items.length ? 1 : 0,
    });
  server.use(
    http.get("*/admin/groups/cities", () => HttpResponse.json([{ id: 1, name: "Hà Nội" }])),
    http.get("*/admin/groups/5/completions", () =>
      page([
        {
          completionId: 11,
          missionCode: "NV-0142",
          missionTitle: "Chợ đêm",
          seasonName: "Mùa 2",
          difficulty: "MEDIUM",
          points: 2,
          stampCount: 4,
          completedAt: "2026-11-29T09:20:00Z",
          status: "CANCELLED",
          faceCount: 3,
          photoHidden: false,
        },
        {
          completionId: 12,
          missionCode: "NV-0143",
          missionTitle: "Hồ Gươm",
          seasonName: "Mùa 2",
          difficulty: "EASY",
          points: 1,
          stampCount: 4,
          completedAt: "2026-11-28T09:20:00Z",
          status: "VALID",
          faceCount: 2,
          photoHidden: true,
        },
      ]),
    ),
    http.get("*/admin/groups/5", () => HttpResponse.json(group)),
    http.get("*/admin/groups", () => page(found)),
    http.post("*/admin/groups/5/:action", async ({ request, params }) => {
      sent.push({ path: String(params.action), body: await request.json() });
      return respond?.() ?? HttpResponse.json({ ...detail, name: "Nhóm Đi Bộ" });
    }),
  );
  render(
    <Providers>
      <GroupScreen />
    </Providers>,
  );
  return sent;
}

const fill = (dialog: HTMLElement, label: RegExp, value: string) =>
  fireEvent.change(within(dialog).getByRole("textbox", { name: label }), { target: { value } });
const press = (dialog: HTMLElement, name: string) =>
  fireEvent.click(within(dialog).getByRole("button", { name }));

describe("GroupScreen (ADM-17)", () => {
  it("luồng chính 1 (ADM-17): hiện danh sách nhóm, bấm dòng thì mở chi tiết", async () => {
    renderScreen({ search: "", found: [row, { ...row, id: 6, name: "Gió Mùa" }] });
    fireEvent.click(await screen.findByText("Gió Mùa"));
    expect(push).toHaveBeenCalledWith("/groups?id=6", { scroll: false });
  });

  it("luồng chính 1 (ADM-17): tìm mã chỉ ra một nhóm thì mở thẳng chi tiết", async () => {
    renderScreen({ search: "q=K7Q2MX" });
    expect(await screen.findByRole("heading", { name: "Đi Đâu Đó" })).toBeInTheDocument();
  });

  it("MSG-A17-04 (ADM-17): không có nhóm khớp thì báo không tìm thấy", async () => {
    renderScreen({ search: "q=zzz", found: [] });
    expect(await screen.findByText("Không tìm thấy nhóm phù hợp.")).toBeInTheDocument();
  });

  it("luồng chính 2 (ADM-17): chi tiết có điểm, hạng, thành viên mở ADM-16, lượt hoàn thành", async () => {
    renderScreen();
    expect(await screen.findByText("18 · hạng 7")).toBeInTheDocument();
    expect(screen.getByText("2 / 10")).toBeInTheDocument();
    expect(screen.getByText("1 yêu cầu")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Minh Anh" })).toHaveAttribute("href", "/users?id=7");
    expect(screen.getByText("Tài khoản đã xóa")).toBeInTheDocument();
    // Voucher phát triển sau
    expect(screen.getAllByRole("tab")).toHaveLength(2);
    fireEvent.mouseDown(screen.getByRole("tab", { name: "Lượt hoàn thành" }), { button: 0 });
    expect(await screen.findByText(/NV-0142 Chợ đêm/)).toBeInTheDocument();
    expect(screen.getByText("Bị hủy")).toBeInTheDocument();
  });

  it("AT-04 (ADM-17), BR-06: xem ảnh kép của lượt; ảnh đã ẩn thì không có nút", async () => {
    renderScreen();
    fireEvent.mouseDown(await screen.findByRole("tab", { name: "Lượt hoàn thành" }), { button: 0 });
    fireEvent.click(await screen.findByRole("button", { name: "Xem ảnh NV-0142 Chợ đêm" }));
    const dialog = await screen.findByRole("dialog", { name: "Ảnh kép của nhiệm vụ Chợ đêm" });
    const photo = within(dialog).getByRole("img", { name: "Ảnh kép của nhiệm vụ Chợ đêm" });
    expect(photo.getAttribute("src")).toMatch(/\/admin\/groups\/5\/completions\/11\/photo$/);
    fireEvent.error(photo);
    expect(within(dialog).getByText(/Không tải được ảnh/)).toBeInTheDocument();
    press(dialog, "Đóng");
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());

    // Bấm ra ngoài ảnh cũng đóng, bấm vào ảnh thì không
    fireEvent.click(screen.getByRole("button", { name: "Xem ảnh NV-0142 Chợ đêm" }));
    const again = await screen.findByRole("dialog");
    fireEvent.click(within(again).getByRole("img", { name: /Chợ đêm/ }));
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    fireEvent.click(again);
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());

    expect(screen.queryByRole("button", { name: /NV-0143/ })).not.toBeInTheDocument();
    expect(screen.getByText("Đã ẩn")).toBeInTheDocument();
  });

  it("AT-01 (ADM-17): nhóm đã giải tán vẫn thấy hạng đã chốt, không có nút sửa", async () => {
    renderScreen({
      group: {
        ...detail,
        status: "DISSOLVED",
        dissolvedAt: "2026-12-10T03:00:00Z",
        seasonRank: null,
        finalRanks: [
          { seasonId: 1, seasonName: "Mùa 1", groupName: "Tên cũ", rank: 3, points: 18 },
        ],
      },
    });
    expect(await screen.findByText("Đã giải tán")).toBeInTheDocument();
    expect(screen.getByText(/Mùa 1: hạng 3 · 18 điểm/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Đặt lại tên" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Ẩn ảnh nhóm" })).not.toBeInTheDocument();
  });

  it("AT-02 (ADM-17), V-01, V-02: đặt lại tên cần tên hợp lệ và lý do 10–300 ký tự", async () => {
    const sent = renderScreen();
    fireEvent.click(await screen.findByRole("button", { name: "Đặt lại tên" }));
    const dialog = await screen.findByRole("dialog", { name: "Đặt lại tên nhóm “Đi Đâu Đó”?" });
    fill(dialog, /Tên mới/, "A");
    fill(dialog, /Lý do/, "Ngắn");
    press(dialog, "Đặt lại tên");
    expect(
      await within(dialog).findByText("Tên nhóm chưa hợp lệ theo quy tắc APP-12."),
    ).toBeInTheDocument();
    expect(within(dialog).getByText("Bạn nhập lý do (10–300 ký tự).")).toBeInTheDocument();
    expect(sent).toEqual([]);

    fill(dialog, /Tên mới/, " Nhóm Đi Bộ ");
    fill(dialog, /Lý do/, "Tên nhóm phản cảm");
    press(dialog, "Đặt lại tên");
    await waitFor(() =>
      expect(sent).toEqual([
        { path: "rename", body: { name: "Nhóm Đi Bộ", reason: "Tên nhóm phản cảm" } },
      ]),
    );
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("V-01 (ADM-17): máy chủ báo từ cấm thì hiện lỗi ngay dưới ô tên", async () => {
    renderScreen({
      respond: () => HttpResponse.json({ code: "MSG-A17-02", status: 400 }, { status: 400 }),
    });
    fireEvent.click(await screen.findByRole("button", { name: "Đặt lại tên" }));
    const dialog = await screen.findByRole("dialog");
    fill(dialog, /Tên mới/, "Từ cấm");
    fill(dialog, /Lý do/, "Tên nhóm phản cảm");
    press(dialog, "Đặt lại tên");
    expect(
      await within(dialog).findByText("Tên nhóm chưa hợp lệ theo quy tắc APP-12."),
    ).toBeInTheDocument();
  });

  it("E1 (ADM-17): mất mạng khi ẩn ảnh thì hiện MSG-A17-01, giữ lý do đã nhập", async () => {
    const sent = renderScreen({ respond: () => HttpResponse.error() });
    fireEvent.click(await screen.findByRole("button", { name: "Ẩn ảnh nhóm" }));
    const dialog = await screen.findByRole("dialog", { name: "Ẩn ảnh nhóm “Đi Đâu Đó”?" });
    fill(dialog, /Lý do/, "Ảnh nhóm phản cảm");
    press(dialog, "Ẩn ảnh nhóm");
    expect(await screen.findByText("Mất kết nối")).toBeInTheDocument();
    expect(within(dialog).getByRole("textbox", { name: /Lý do/ })).toHaveValue("Ảnh nhóm phản cảm");
    expect(sent[0]).toEqual({ path: "hide-avatar", body: { reason: "Ảnh nhóm phản cảm" } });
  });

  it("AT-03 (ADM-17): ảnh đã bị ẩn thì không còn nút Ẩn ảnh nhóm", async () => {
    renderScreen({ group: { ...detail, avatarUrl: null, avatarHidden: true } });
    expect(await screen.findByText("Ảnh đã bị ẩn")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Ẩn ảnh nhóm" })).not.toBeInTheDocument();
  });

  it("Tab đang mở và trang lịch sử (ADM-17) nằm trên URL", async () => {
    renderScreen({ search: "id=5&historyTab=completions" });
    expect(await screen.findByText(/NV-0142 Chợ đêm/)).toBeInTheDocument();
  });
});
