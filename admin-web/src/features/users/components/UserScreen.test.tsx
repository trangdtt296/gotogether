import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import type { AdminRole } from "@/lib/auth/permissions";
import { SessionProvider } from "@/lib/auth/session-context";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { UserScreen } from "./UserScreen";

afterEach(clearToasts);

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
vi.mock("next/navigation", () => ({
  useSearchParams: () => useTestSearchParams(),
}));

const user = {
  id: 7,
  code: "GT-000007",
  username: "minh.anh",
  displayName: "Minh Anh",
  email: "minh.anh+go@googlemail.com",
  avatarUrl: null,
  loginMethods: ["PASSWORD", "GOOGLE"],
  mainCityName: "Hà Nội",
  birthYear: 2001,
  birthDate: null as string | null,
  gender: "FEMALE",
  joinedAt: "2026-09-12T03:00:00Z",
  status: "ACTIVE",
  purgeAfter: null as string | null,
  lockReason: null,
  lockedAt: null,
};

function renderScreen({
  search = "q=minhanh@gmail.com",
  role = "MODERATOR",
  found = [user],
  detail = user,
  lock,
}: {
  search?: string;
  role?: AdminRole;
  found?: object[];
  detail?: object;
  lock?: () => Response;
} = {}) {
  openUrl(`/users?${search}`);
  const sent: { path: string; body: unknown }[] = [];
  const page = (items: object[]) =>
    HttpResponse.json({
      items,
      page: 1,
      size: 10,
      totalItems: items.length,
      totalPages: items.length ? 1 : 0,
    });
  const record = async (request: Request) =>
    sent.push({
      path: new URL(request.url).pathname.split("/users/")[1] ?? "",
      body: await request.json(),
    });
  server.use(
    http.get("*/admin/users/7/reports", () =>
      page([
        {
          reportId: 31,
          queue: "USER_REPORT",
          category: "OTHER",
          description: "Xin sửa ngày sinh",
          sentAt: "2026-12-20T03:00:00Z",
          status: "NEW",
        },
      ]),
    ),
    http.get("*/admin/data-export-requests", () => page([])),
    http.get("*/admin/users/7/:tab", () => page([])),
    http.get("*/admin/users/7", () => HttpResponse.json(detail)),
    http.get("*/admin/users", () => page(found)),
    http.post("*/admin/users/7/:action", async ({ request }) => {
      await record(request);
      return lock?.() ?? HttpResponse.json({ ...user, status: "LOCKED" });
    }),
    http.put("*/admin/users/7/birth-date", async ({ request }) => {
      await record(request);
      return HttpResponse.json({ code: "MSG-A16-02", status: 400 }, { status: 400 });
    }),
  );
  render(
    <Providers>
      <SessionProvider session={{ email: "a@b.c", role }}>
        <UserScreen />
      </SessionProvider>
    </Providers>,
  );
  return sent;
}

const fillReason = (dialog: HTMLElement, value: string) =>
  fireEvent.change(within(dialog).getByRole("textbox", { name: /Lý do/ }), { target: { value } });

describe("UserScreen (ADM-16)", () => {
  it("AT-01 (ADM-16): tìm email chỉ ra một người thì mở thẳng hồ sơ", async () => {
    renderScreen();
    expect(await screen.findByRole("heading", { name: "Minh Anh" })).toBeInTheDocument();
    expect(screen.getByText("@minh.anh · GT-000007")).toBeInTheDocument();
    expect(screen.getByText("Mật khẩu, Google")).toBeInTheDocument();
    const history = screen.getByRole("tablist", { name: "Lịch sử của người dùng" });
    expect(within(history).getAllByRole("tab")).toHaveLength(7);
  });

  it("AT-02 (ADM-16): khóa tài khoản hỏi MSG-A16-01 kèm lý do, xong thì hiện Bị khóa", async () => {
    const sent = renderScreen();
    fireEvent.click(await screen.findByRole("button", { name: "Khóa tài khoản" }));
    const dialog = await screen.findByRole("dialog", { name: "Khóa tài khoản minh.anh?" });
    expect(dialog).toHaveTextContent(
      "Người dùng bị đăng xuất ngay và không đăng nhập được tới khi mở khóa.",
    );
    // V-01
    fillReason(dialog, "Ngắn");
    fireEvent.click(within(dialog).getByRole("button", { name: "Khóa" }));
    expect(await within(dialog).findByText("Bạn nhập lý do (10–300 ký tự).")).toBeInTheDocument();
    expect(sent).toEqual([]);

    fillReason(dialog, " Gian lận ảnh nhiều lần ");
    fireEvent.click(within(dialog).getByRole("button", { name: "Khóa" }));
    await waitFor(() =>
      expect(sent).toEqual([{ path: "7/lock", body: { reason: "Gian lận ảnh nhiều lần" } }]),
    );
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("A1 (ADM-16): tài khoản bị khóa thì có nút Mở khóa", async () => {
    const sent = renderScreen({ detail: { ...user, status: "LOCKED", lockReason: "Gian lận" } });
    fireEvent.click(await screen.findByRole("button", { name: "Mở khóa" }));
    const dialog = await screen.findByRole("dialog", { name: "Mở khóa tài khoản minh.anh?" });
    fillReason(dialog, "Đã xác minh nhầm lẫn");
    fireEvent.click(within(dialog).getByRole("button", { name: "Mở khóa" }));
    await waitFor(() => expect(sent[0]?.path).toBe("7/unlock"));
  });

  it("E1 (ADM-16): không tìm thấy thì hiện MSG-A16-03", async () => {
    renderScreen({ found: [] });
    expect(await screen.findByText("Không tìm thấy người dùng phù hợp.")).toBeInTheDocument();
  });

  it("E2 (ADM-16): mất mạng khi khóa thì hiện MSG-A16-04, giữ lý do đã nhập", async () => {
    renderScreen({ lock: () => HttpResponse.error() });
    fireEvent.click(await screen.findByRole("button", { name: "Khóa tài khoản" }));
    const dialog = await screen.findByRole("dialog");
    fillReason(dialog, "Gian lận ảnh nhiều lần");
    fireEvent.click(within(dialog).getByRole("button", { name: "Khóa" }));
    expect(await screen.findByText("Mất kết nối")).toBeInTheDocument();
    expect(within(dialog).getByRole("textbox", { name: /Lý do/ })).toHaveValue(
      "Gian lận ảnh nhiều lần",
    );
  });

  it("nhiều kết quả (ADM-16): hiện danh sách, bấm dòng thì mở hồ sơ", async () => {
    renderScreen({ search: "q=minh", found: [user, { ...user, id: 8, displayName: "Minh Hà" }] });
    fireEvent.click(await screen.findByText("Minh Hà"));
    expect(window.location.pathname + window.location.search).toBe("/users?q=minh&id=8");
  });

  it("AT-05 (ADM-16): chưa nhập từ khóa thì hiện danh sách, chỉ một người cũng không tự mở", async () => {
    renderScreen({ search: "" });
    expect(
      screen.getByRole("tab", { name: "Danh sách người dùng", selected: true }),
    ).toBeInTheDocument();
    const table = await screen.findByRole("table", { name: "Danh sách người dùng" });
    fireEvent.click(await within(table).findByText("Minh Anh"));
    expect(window.location.pathname + window.location.search).toBe("/users?id=7");
    expect(await screen.findByRole("heading", { name: "Minh Anh" })).toBeInTheDocument();
  });

  it("AT-05 (ADM-16): mở hồ sơ từ danh sách thì có nút về danh sách", async () => {
    renderScreen({ search: "id=7" });
    fireEvent.click(await screen.findByRole("button", { name: "Về danh sách người dùng" }));
    expect(await screen.findByRole("table", { name: "Danh sách người dùng" })).toBeInTheDocument();
    expect(window.location.pathname + window.location.search).toBe("/users");
  });

  it("luồng chính 4 (ADM-16): tab Yêu cầu bản sao dữ liệu có dòng giải thích", async () => {
    renderScreen({ search: "tab=data-requests" });
    expect(
      await screen.findByRole("tab", { name: /Yêu cầu bản sao dữ liệu/, selected: true }),
    ).toBeInTheDocument();
    expect(
      screen.getByText(/Người chơi xin bản sao dữ liệu cá nhân của họ từ trang web/),
    ).toBeInTheDocument();
  });

  it("BR-03 (ADM-16): Kiểm duyệt chỉ thấy năm sinh, không có nút Sửa ngày sinh", async () => {
    renderScreen();
    expect(await screen.findByText("Năm sinh")).toBeInTheDocument();
    expect(screen.getByText("2001")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Sửa ngày sinh" })).not.toBeInTheDocument();
  });

  it("BR-04 (ADM-16): tài khoản chờ xóa chỉ xem, ghi ngày xóa vĩnh viễn", async () => {
    renderScreen({
      role: "ADMIN",
      detail: { ...user, status: "PENDING_DELETION", purgeAfter: "2027-01-20T03:00:00Z" },
    });
    expect(await screen.findByText(/Xóa vĩnh viễn ngày 20\/01\/2027/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Khóa tài khoản" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Sửa ngày sinh" })).not.toBeInTheDocument();
  });

  it("V-02 (ADM-16): sửa ngày sinh theo báo cáo, dưới 16 tuổi thì hiện MSG-A16-02", async () => {
    const sent = renderScreen({ role: "ADMIN", detail: { ...user, birthDate: "2001-05-20" } });
    expect(await screen.findByText("20/05/2001")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Sửa ngày sinh" }));
    const dialog = await screen.findByRole("dialog", { name: "Sửa ngày sinh" });
    const report = await within(dialog).findByRole("combobox");
    fireEvent.keyDown(report, { key: "ArrowDown" });
    fireEvent.click(await screen.findByRole("option", { name: /#31/ }));
    fireEvent.change(within(dialog).getByLabelText(/Ngày sinh mới/), {
      target: { value: "2015-01-02" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Lưu" }));

    expect(
      await screen.findByText("Ngày sinh này dưới 16 tuổi, không lưu được."),
    ).toBeInTheDocument();
    expect(sent).toEqual([
      { path: "7/birth-date", body: { birthDate: "2015-01-02", reportId: 31 } },
    ]);
  });

  it("Lịch sử (ADM-16): tab đang mở nằm trên URL, mở người khác thì về tab đầu", async () => {
    renderScreen({ search: "id=7&historyTab=reports&historyPage=2" });
    const reports = await screen.findByRole("tab", { name: "Báo cáo" });
    expect(reports).toHaveAttribute("aria-selected", "true");
    fireEvent.mouseDown(screen.getByRole("tab", { name: "Tem" }));
    await waitFor(() => expect(window.location.search).toBe("?id=7&historyTab=stamps"));
  });
});
