import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { ModerationScreen } from "./ModerationScreen";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
let search = "id=7";
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/moderation",
  useSearchParams: () => new URLSearchParams(search),
}));

const completion = {
  id: 31,
  missionCode: "NV-0139",
  missionTitle: "Đạp xe Hồ Tây",
  difficulty: "HARD",
  points: 3,
  groupName: "Gió Mùa",
  cityName: "Hà Nội",
  seasonName: "Mùa 1",
  seasonFinalized: false,
  memberCount: 4,
  stampCount: 4,
  submittedById: 55,
  submittedByName: "Quang",
  submittedByUsername: "quang.ha",
  submittedByStatus: "ACTIVE",
  completedAt: "2026-12-20T03:00:00Z",
  faceCount: 3,
  photoHidden: false,
  status: "VALID",
};
const item = {
  id: 7,
  queue: "USER_REPORT",
  category: "OTHER",
  description: "Nhóm này chụp ảnh in, không đi thật.",
  reporterName: "Minh Anh",
  reporterCode: "GT-000123",
  canReply: true,
  sentAt: "2026-12-22T03:00:00Z",
  dueAt: "2026-12-25T03:00:00Z",
  overdue: false,
  status: "IN_PROGRESS",
  attachmentIds: [],
  completion,
  history: [],
  handlerName: null,
};

/** Trả về các nội dung đã gửi khi bấm Xác nhận. */
function renderScreen(overrides: object = {}, decision?: () => Response) {
  const sent: unknown[] = [];
  const current = { ...item, ...overrides };
  server.use(
    http.get("*/admin/moderation/items", () =>
      HttpResponse.json({
        items: [
          {
            id: 7,
            category: "OTHER",
            reporterName: "Minh Anh",
            sentAt: item.sentAt,
            dueAt: item.dueAt,
            overdue: true,
            status: "IN_PROGRESS",
          },
        ],
        page: 1,
        size: 10,
        totalItems: 1,
        totalPages: 1,
      }),
    ),
    http.get("*/admin/moderation/pending-counts", () =>
      HttpResponse.json({ userReports: 7, photoRemovals: 2 }),
    ),
    http.post("*/admin/moderation/items/7/review", () => HttpResponse.json(current)),
    http.delete("*/admin/moderation/items/7/review", () => new HttpResponse(null, { status: 204 })),
    http.post("*/admin/moderation/items/7/decision", async ({ request }) => {
      sent.push(await request.json());
      return (
        decision?.() ??
        HttpResponse.json({
          ...current,
          status: "RESPONDED",
          action: "DISMISS",
          handledByName: "Lan",
        })
      );
    }),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <ModerationScreen />
    </QueryClientProvider>,
  );
  return sent;
}

const confirm = () => fireEvent.click(screen.getByRole("button", { name: "Xác nhận xử lý" }));
const reply = (text: string) =>
  fireEvent.change(screen.getByRole("textbox", { name: /Trả lời người báo cáo/ }), {
    target: { value: text },
  });

describe("ModerationScreen (ADM-15)", () => {
  afterEach(() => {
    search = "id=7";
  });

  it("STT 1 (ADM-15): hàng chờ có mục mà chưa mở thì nhắc chọn; hàng chờ trống thì chỉ còn bảng", async () => {
    search = "";
    renderScreen();
    expect(await screen.findByText("Chưa mở mục nào")).toBeInTheDocument();
    cleanup();

    server.use(
      http.get("*/admin/moderation/items", () =>
        HttpResponse.json({ items: [], page: 1, size: 10, totalItems: 0, totalPages: 0 }),
      ),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <ModerationScreen />
      </QueryClientProvider>,
    );
    expect(await screen.findByText("Không có mục nào đang chờ")).toBeInTheDocument();
    expect(screen.queryByText("Chưa mở mục nào")).not.toBeInTheDocument();
  });

  it("AT-01 (ADM-15): chọn Hủy lượt hoàn thành thì hỏi MSG-A15-01, bấm Hủy lượt mới gửi", async () => {
    const sent = renderScreen();
    fireEvent.click(await screen.findByRole("radio", { name: "Hủy lượt hoàn thành" }));
    confirm();

    const dialog = await screen.findByRole("dialog", { name: "Hủy lượt hoàn thành?" });
    expect(dialog).toHaveTextContent(
      "Nhóm Gió Mùa bị trừ 3 điểm, 4 thành viên mất tem nhiệm vụ này.",
    );
    expect(sent).toEqual([]);
    fireEvent.click(within(dialog).getByRole("button", { name: "Hủy lượt" }));

    await waitFor(() =>
      expect(sent).toEqual([{ action: "CANCEL_COMPLETION", note: null, reply: null }]),
    );
  });

  it("AT-02 (ADM-15): nhập trả lời, xác nhận thì gửi và mục thành Đã phản hồi", async () => {
    const sent = renderScreen({ completion: null });
    fireEvent.click(await screen.findByRole("radio", { name: "Không xử lý vi phạm" }));
    reply("  Đội đã sửa vị trí nhiệm vụ.  ");
    confirm();

    expect(await screen.findByText("Kết quả")).toBeInTheDocument();
    expect(screen.getByText("Đã phản hồi")).toBeInTheDocument();
    expect(sent).toEqual([{ action: "DISMISS", note: null, reply: "Đội đã sửa vị trí nhiệm vụ." }]);
  });

  it("V-01 (ADM-15): trả lời dưới 10 ký tự thì hiện MSG-A15-04 và không gửi", async () => {
    const sent = renderScreen();
    fireEvent.click(await screen.findByRole("radio", { name: "Không xử lý vi phạm" }));
    reply("Ngắn");
    confirm();

    expect(await screen.findByText("Nội dung trả lời 10–1.000 ký tự.")).toBeInTheDocument();
    expect(sent).toEqual([]);
  });

  it("A6 (ADM-15): yêu cầu gỡ ảnh phải trả lời mới xác nhận được", async () => {
    const sent = renderScreen({ queue: "PHOTO_REMOVAL" });
    fireEvent.click(await screen.findByRole("radio", { name: "Ẩn ảnh" }));
    confirm();

    expect(await screen.findByText("Nội dung trả lời 10–1.000 ký tự.")).toBeInTheDocument();
    expect(sent).toEqual([]);
  });

  it("A3 (ADM-15): khóa tài khoản cần lý do 10–300 ký tự, hỏi MSG-A16-01 rồi mới gửi", async () => {
    const sent = renderScreen();
    fireEvent.click(await screen.findByRole("radio", { name: /Khóa tài khoản.*Quang/ }));
    confirm();
    expect(await screen.findByText("Bạn nhập lý do (10–300 ký tự).")).toBeInTheDocument();

    fireEvent.change(screen.getByRole("textbox", { name: /Ghi chú nội bộ/ }), {
      target: { value: "Gian lận ảnh nhiều lần" },
    });
    confirm();
    const dialog = await screen.findByRole("dialog", { name: "Khóa tài khoản quang.ha?" });
    expect(sent).toEqual([]);
    fireEvent.click(within(dialog).getByRole("button", { name: "Khóa" }));
    await waitFor(() =>
      expect(sent).toEqual([
        { action: "LOCK_ACCOUNT", note: "Gian lận ảnh nhiều lần", reply: null },
      ]),
    );
  });

  it("A3 (ADM-15): người gửi ảnh đã bị khóa thì không khóa lại được", async () => {
    renderScreen({ completion: { ...completion, submittedByStatus: "LOCKED" } });
    expect(await screen.findByRole("radio", { name: /Khóa tài khoản/ })).toBeDisabled();
  });

  it("A5 (ADM-15): chưa gắn lượt thì không chọn được Ẩn ảnh, Hủy lượt", async () => {
    renderScreen({ completion: null });
    expect(await screen.findByRole("radio", { name: "Ẩn ảnh" })).toBeDisabled();
    expect(screen.getByRole("radio", { name: "Hủy lượt hoàn thành" })).toBeDisabled();
    expect(screen.getByRole("radio", { name: /Khóa tài khoản/ })).toBeDisabled();
    expect(screen.getByRole("radio", { name: "Không xử lý vi phạm" })).toBeEnabled();
  });

  it("BR-06 (ADM-15): mùa đã chốt thì khóa Hủy lượt, vẫn ẩn được ảnh", async () => {
    renderScreen({ completion: { ...completion, seasonFinalized: true } });
    expect(await screen.findByRole("radio", { name: "Hủy lượt hoàn thành" })).toBeDisabled();
    expect(screen.getByText("Mùa đã chốt, không hủy được lượt này.")).toBeInTheDocument();
    expect(screen.getByRole("radio", { name: "Ẩn ảnh" })).toBeEnabled();
  });

  it("E1 (ADM-15): người khác đang mở thì hiện MSG-A15-02 và chỉ xem", async () => {
    renderScreen({ handlerName: "Lan" });
    const dialog = await screen.findByRole("dialog", { name: "Đang được xử lý" });
    expect(dialog).toHaveTextContent("Lan đang xử lý mục này.");
    fireEvent.click(within(dialog).getByRole("button", { name: "Đã hiểu" }));

    expect(await screen.findByRole("button", { name: "Xác nhận xử lý" })).toBeDisabled();
    expect(screen.getByRole("radio", { name: "Không xử lý vi phạm" })).toBeDisabled();
  });

  it("E2 (ADM-15): mất mạng thì hiện MSG-A15-03, giữ nội dung đã nhập", async () => {
    renderScreen({}, () => HttpResponse.error());
    fireEvent.click(await screen.findByRole("radio", { name: "Không xử lý vi phạm" }));
    reply("Đội đã xử lý xong.");
    confirm();

    expect(
      await screen.findByText("Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại."),
    ).toBeInTheDocument();
    expect(screen.getByRole("textbox", { name: /Trả lời người báo cáo/ })).toHaveValue(
      "Đội đã xử lý xong.",
    );
  });

  it("luồng chính 1 (ADM-15): tab có số mục chờ, không có tab Ảnh nghi ngờ, mục trễ ghi Quá hạn", async () => {
    renderScreen();
    expect(await screen.findByLabelText("7 việc chờ xử lý")).toBeInTheDocument();
    expect(screen.getByLabelText("2 việc chờ xử lý")).toBeInTheDocument();
    expect(screen.getAllByRole("tab")).toHaveLength(2);
    expect(await screen.findByText("Quá hạn")).toBeInTheDocument();
  });
});
