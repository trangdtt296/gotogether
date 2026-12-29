import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { ToastProvider } from "@/components/ui";
import { requireMsg } from "@/lib/messages";
import { server } from "@/test/msw/server";
import { ManualPushScreen } from "./ManualPushScreen";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
Element.prototype.scrollIntoView = vi.fn();
Element.prototype.hasPointerCapture = vi.fn(() => false);
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/notifications",
  useSearchParams: () => new URLSearchParams(),
}));

const row = {
  id: 5,
  sentAt: "2026-12-24T03:00:00Z",
  senderName: "Lan",
  audience: "CITY",
  cityName: "Hà Nội",
  category: "NEW_MISSION",
  title: "Tuần cuối mùa rồi!",
  body: "Còn 3 nhiệm vụ.",
  targetScreen: "APP-07",
  status: "SENT",
  recipientCount: 4120,
  pushedCount: 3900,
  openedCount: 1566,
};

let previews: Record<string, unknown>[];
let sent: Record<string, unknown>[];

function renderScreen({
  preview = { recipientCount: 1200, pushCount: 1100, limitedCount: 30 },
  rows = [row],
}: { preview?: object; rows?: object[] } = {}) {
  previews = [];
  sent = [];
  server.use(
    http.get("*/api/admin/cities", () => HttpResponse.json([{ id: 1, name: "Hà Nội" }])),
    http.get("*/api/admin/notifications", () =>
      HttpResponse.json({
        items: rows,
        page: 1,
        size: 10,
        totalItems: rows.length,
        totalPages: 1,
      }),
    ),
    http.post("*/api/admin/notifications/preview", async ({ request }) => {
      previews.push((await request.json()) as Record<string, unknown>);
      return HttpResponse.json(preview);
    }),
    http.post("*/api/admin/notifications", async ({ request }) => {
      sent.push((await request.json()) as Record<string, unknown>);
      return new HttpResponse(null, { status: 204 });
    }),
  );
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}
    >
      <ToastProvider>
        <ManualPushScreen />
      </ToastProvider>
    </QueryClientProvider>,
  );
}

const type = (label: RegExp, value: string) =>
  fireEvent.change(screen.getByRole("textbox", { name: label }), { target: { value } });
const pressSend = () => fireEvent.click(screen.getByRole("button", { name: "Gửi" }));
const pick = async (label: RegExp, option: string) => {
  fireEvent.keyDown(screen.getByRole("combobox", { name: label }), { key: "Enter" });
  fireEvent.keyDown(await screen.findByRole("option", { name: option }), { key: "Enter" });
};

test("AC-01 (ADM-21): bấm Gửi thì hiện MSG-A21-01 kèm số người, xác nhận mới gửi", async () => {
  renderScreen();
  type(/Tiêu đề/, " Tuần này đi đâu? ");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  pressSend();

  const dialog = await screen.findByRole("dialog", { name: "Gửi thông báo này?" });
  expect(dialog).toHaveTextContent("Gửi rồi không thu hồi được.");
  for (const text of ["Tuần này đi đâu?", "Rủ nhóm đi ngay!", "Tất cả người chơi", "Trang chủ"]) {
    expect(within(dialog).getByText(text)).toBeInTheDocument();
  }
  expect(within(dialog).getByText("1.100").parentElement).toHaveTextContent("Hiện trên điện thoại");
  expect(within(dialog).getByText("1.200").parentElement).toHaveTextContent(
    "Có trong mục Thông báo của app",
  );
  expect(within(dialog).queryByRole("alert")).not.toBeInTheDocument();
  expect(dialog).toHaveTextContent(
    "30 người đã nhận đủ thông báo trong 7 ngày qua nên chỉ thấy trong app.",
  );
  expect(sent).toHaveLength(0);

  fireEvent.click(within(dialog).getByRole("button", { name: "Gửi cho 1.200 người" }));
  expect(await screen.findByText("Đã gửi thông báo tới 1.200 người.")).toBeInTheDocument();
  expect(sent).toEqual(previews);
  expect(sent[0]).toMatchObject({
    audience: "ALL",
    cityId: null,
    category: "NEW_MISSION",
    title: "Tuần này đi đâu?",
    body: "Rủ nhóm đi ngay!",
    target: "HOME",
    clientRequestId: expect.stringMatching(/^[0-9a-f-]{36}$/),
  });
  expect(screen.getByRole("textbox", { name: /Tiêu đề/ })).toHaveValue("");
});

test("AT-01 (ADM-21): gửi loại Hoạt động của nhóm theo thành phố", async () => {
  renderScreen();
  await pick(/Đối tượng/, "Theo thành phố");
  type(/Tiêu đề/, "Tuần này đi đâu?");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  await pick(/Loại thông báo/, "Hoạt động của nhóm");
  pressSend();
  expect(await screen.findByText("Chọn thành phố.")).toBeInTheDocument();
  expect(previews).toHaveLength(0);

  await pick(/Thành phố/, "Hà Nội");
  pressSend();
  expect(within(await screen.findByRole("dialog")).getByText("Hà Nội")).toBeInTheDocument();
  expect(previews[0]).toMatchObject({ audience: "CITY", cityId: 1, category: "GROUP_ACTIVITY" });
});

test("AT-02 (ADM-21): 23:00 bấm Gửi thì hiện MSG-A21-03, không gửi", async () => {
  renderScreen();
  server.use(
    http.post("*/api/admin/notifications/preview", () =>
      HttpResponse.json({ status: 409, code: "MSG-A21-03" }, { status: 409 }),
    ),
  );
  type(/Tiêu đề/, "Tuần này đi đâu?");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  pressSend();
  expect(await screen.findByText(requireMsg("MSG-A21-03").body)).toBeInTheDocument();
  expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  expect(sent).toHaveLength(0);
});

test("V-01 (ADM-21): tiêu đề trống, quá 50 hoặc nội dung quá 150 ký tự thì báo lỗi", async () => {
  renderScreen();
  pressSend();
  expect(await screen.findByText("Nhập tiêu đề.")).toBeInTheDocument();
  expect(screen.getByText("Nhập nội dung.")).toBeInTheDocument();
  type(/Tiêu đề/, "a".repeat(51));
  type(/Nội dung/, "a".repeat(151));
  await waitFor(() => expect(screen.getAllByText(requireMsg("MSG-A21-02").body)).toHaveLength(2));
  expect(previews).toHaveLength(0);
});

test("AT-03 (ADM-21): ai cũng đủ lượt thì báo chỉ thấy trong app, vẫn gửi được", async () => {
  renderScreen({ preview: { recipientCount: 12, pushCount: 0, limitedCount: 12 } });
  type(/Tiêu đề/, "Tuần này đi đâu?");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  pressSend();
  const dialog = await screen.findByRole("dialog");
  expect(within(dialog).getByRole("alert")).toHaveTextContent(
    "Người bật thông báo đều đã nhận đủ trong 7 ngày qua. Lần này họ chỉ thấy khi mở app.",
  );
  fireEvent.click(within(dialog).getByRole("button", { name: "Gửi cho 12 người" }));
  await waitFor(() => expect(sent).toHaveLength(1));
});

test("AC-01 (ADM-21): đối tượng chưa có ai thì khóa nút Gửi trong hộp xác nhận", async () => {
  renderScreen({ preview: { recipientCount: 0, pushCount: 0, limitedCount: 0 } });
  type(/Tiêu đề/, "Tuần này đi đâu?");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  pressSend();
  const dialog = await screen.findByRole("dialog");
  expect(within(dialog).getByRole("button", { name: "Gửi cho 0 người" })).toBeDisabled();
  expect(within(dialog).getByRole("alert")).toHaveTextContent("chưa có người chơi nào");
});

test("AT-05 (ADM-21): không máy nào nhận đẩy thì cảnh báo nhưng vẫn gửi được", async () => {
  renderScreen({ preview: { recipientCount: 3, pushCount: 0, limitedCount: 0 } });
  type(/Tiêu đề/, "Tuần này đi đâu?");
  type(/Nội dung/, "Rủ nhóm đi ngay!");
  pressSend();
  const dialog = await screen.findByRole("dialog");
  expect(within(dialog).getByRole("alert")).toHaveTextContent(
    "Chưa có điện thoại nào nhận được. Người chơi chỉ thấy khi mở app.",
  );
  expect(dialog).not.toHaveTextContent("nhận đủ");
  fireEvent.click(within(dialog).getByRole("button", { name: "Gửi cho 3 người" }));
  await waitFor(() => expect(sent).toHaveLength(1));
});

test("BR-05 (ADM-21): không có loại Sự kiện và vé", async () => {
  renderScreen();
  fireEvent.keyDown(screen.getByRole("combobox", { name: /Loại thông báo/ }), { key: "Enter" });
  expect(await screen.findAllByRole("option")).toHaveLength(3);
  expect(screen.queryByRole("option", { name: /vé/ })).not.toBeInTheDocument();
});

test("AT-04 (ADM-21): lịch sử có người gửi, đối tượng, người nhận, người mở", async () => {
  renderScreen({ rows: [row, { ...row, id: 4, status: "FAILED", title: "Dở" }] });
  const table = await screen.findByRole("table", { name: "Lịch sử gửi" });
  const line = (await within(table).findByText("Tuần cuối mùa rồi!")).closest("tr")!;
  for (const text of ["24/12/2026 10:00", "Lan", "Hà Nội", "4.120", "3.900 nhận đẩy", "38%"]) {
    expect(line).toHaveTextContent(text);
  }
  expect(within(table).getByText("Gửi đẩy dở")).toBeInTheDocument();
});
