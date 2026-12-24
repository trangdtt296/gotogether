import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { DeleteAccountScreen } from "./DeleteAccountScreen";

const BASE = "*/api/public/account-deletion";
const problem = (status: number, code: string, params?: Record<string, unknown>) =>
  HttpResponse.json({ code, params }, { status });

const renderScreen = () =>
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { mutations: { retry: false } } })}
    >
      <DeleteAccountScreen />
    </QueryClientProvider>,
  );

const codeSent = () =>
  server.use(
    http.post(`${BASE}/code`, () => HttpResponse.json({ ttlMinutes: 5, resendAfterSeconds: 60 })),
  );

async function toCodeStep(email = "ten@congty.vn") {
  fireEvent.change(screen.getByLabelText(/Email của tài khoản/), { target: { value: email } });
  fireEvent.click(screen.getByRole("checkbox"));
  fireEvent.click(screen.getByRole("button", { name: "Gửi mã xác nhận" }));
  return screen.findByLabelText("Mã xác nhận");
}

describe("DeleteAccountScreen (ADM-24)", () => {
  it("AT-01 (ADM-24): email công ty, nhập mã, xem tóm tắt, xác nhận thì hiện MSG-A24-02", async () => {
    codeSent();
    server.use(
      http.post(`${BASE}/verify`, () =>
        HttpResponse.json({
          token: "t1",
          username: "minhanh",
          groups: [{ name: "Nhóm Đi Đâu Đó", leader: true }],
          purgeAfter: null,
        }),
      ),
      http.post(`${BASE}/confirm`, async ({ request }) => {
        expect(await request.json()).toEqual({ token: "t1" });
        return HttpResponse.json({ purgeAfter: "2027-01-23T03:00:00Z" });
      }),
    );
    renderScreen();

    fireEvent.change(await toCodeStep(), { target: { value: "270419" } });

    expect(await screen.findByText("@minhanh")).toBeInTheDocument();
    expect(screen.getByText("Nhóm Đi Đâu Đó")).toBeInTheDocument();
    expect(screen.getByText("Trưởng nhóm")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Xác nhận xóa" }));
    expect(await screen.findByText("Đã nhận yêu cầu xóa")).toBeInTheDocument();
    expect(screen.getByText(/xóa vĩnh viễn vào 23\/01\/2027/)).toBeInTheDocument();
  });

  it("AT-02 (ADM-24): gửi mã xong hiện MSG-A24-01, không nói email có tài khoản hay không", async () => {
    codeSent();
    renderScreen();
    await toCodeStep("khongco@example.com");
    expect(
      screen.getByText("Nếu email có tài khoản GoTogether, mã xác nhận đã được gửi tới hộp thư."),
    ).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /Gửi lại mã sau/ })).toBeDisabled();
  });

  it("AC-01, V-01 (ADM-24): chưa tích thì không gửi được, email sai thì báo lỗi dưới ô", async () => {
    renderScreen();
    const submit = screen.getByRole("button", { name: "Gửi mã xác nhận" });
    expect(submit).toBeDisabled();
    fireEvent.click(screen.getByRole("checkbox"));
    fireEvent.change(screen.getByLabelText(/Email của tài khoản/), { target: { value: "abc" } });
    fireEvent.click(submit);
    expect(await screen.findByText(/Email chưa đúng định dạng/)).toBeInTheDocument();
  });

  it("V-02, E3 (ADM-24): mã sai hiện MSG-04-01 kèm số lần còn lại, xóa ô để nhập lại", async () => {
    codeSent();
    server.use(http.post(`${BASE}/verify`, () => problem(400, "MSG-04-01", { n: 4 })));
    renderScreen();
    const input = await toCodeStep();
    fireEvent.change(input, { target: { value: "111111" } });
    expect(await screen.findByText("Mã chưa đúng. Bạn còn 4 lần thử.")).toBeInTheDocument();
    expect(input).toHaveValue("");
  });

  it("E2 (ADM-24): tài khoản đang chờ xóa thì hiện ngày xóa và cách khôi phục", async () => {
    codeSent();
    server.use(
      http.post(`${BASE}/verify`, () =>
        HttpResponse.json({ token: null, groups: [], purgeAfter: "2027-01-10T03:00:00Z" }),
      ),
    );
    renderScreen();
    fireEvent.change(await toCodeStep(), { target: { value: "270419" } });
    expect(await screen.findByText("Tài khoản đang chờ xóa")).toBeInTheDocument();
    expect(screen.getByText(/10\/01\/2027.*Khôi phục tài khoản/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Xác nhận xóa" })).not.toBeInTheDocument();
  });

  it("Phiên xác nhận hết hạn (ADM-24): hiện MSG-A24-03, bấm Gửi mã mới thì về bước đầu", async () => {
    codeSent();
    server.use(
      http.post(`${BASE}/verify`, () =>
        HttpResponse.json({ token: "t1", username: "a", groups: [], purgeAfter: null }),
      ),
      http.post(`${BASE}/confirm`, () => problem(410, "MSG-A24-03")),
    );
    renderScreen();
    fireEvent.change(await toCodeStep(), { target: { value: "270419" } });
    fireEvent.click(await screen.findByRole("button", { name: "Xác nhận xóa" }));
    fireEvent.click(await screen.findByRole("button", { name: "Gửi mã mới" }));
    expect(await screen.findByLabelText(/Email của tài khoản/)).toBeInTheDocument();
  });

  it("A1 (ADM-24): gửi yêu cầu gỡ ảnh, hiện MSG-A24-04; ảnh sai loại thì báo MSG-43-05", async () => {
    let sent = 0;
    server.use(
      http.post("*/api/public/photo-removal-requests", ({ request }) => {
        expect(request.headers.get("content-type")).toMatch(/multipart\/form-data/);
        sent++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderScreen();
    fireEvent.click(screen.getByRole("button", { name: "Chỉ yêu cầu gỡ ảnh có mặt tôi" }));
    fireEvent.change(screen.getByLabelText("Thêm ảnh"), {
      target: { files: [new File(["x"], "a.gif", { type: "image/gif" })] },
    });
    expect(screen.getByText("Ảnh phải là JPG hoặc PNG và không quá 10 MB.")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Thêm ảnh"), {
      target: { files: [new File(["x"], "a.png", { type: "image/png" })] },
    });
    expect(screen.getByText("a.png")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Gửi yêu cầu" }));
    expect(await screen.findByText(/ít nhất 10 ký tự/)).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText(/Email liên hệ/), { target: { value: "a@b.vn" } });
    fireEvent.change(screen.getByLabelText(/Mô tả ảnh/), {
      target: { value: "Tôi đứng bên trái, Hồ Gươm 20/12." },
    });
    fireEvent.click(screen.getByRole("button", { name: "Gửi yêu cầu" }));
    expect(await screen.findByText("Đã nhận yêu cầu gỡ ảnh")).toBeInTheDocument();
    expect(sent).toBe(1);
  });

  it("AT-04 (ADM-24): yêu cầu bản sao dữ liệu, mã đúng thì hiện MSG-A24-07 kèm hạn gửi", async () => {
    server.use(
      http.post("*/api/public/data-export/code", () =>
        HttpResponse.json({ ttlMinutes: 5, resendAfterSeconds: 60 }),
      ),
      http.post("*/api/public/data-export/verify", async ({ request }) => {
        expect(await request.json()).toEqual({ email: "ten@congty.vn", code: "270419" });
        return HttpResponse.json({ dueAt: "2027-01-03T03:00:00Z" });
      }),
    );
    renderScreen();
    fireEvent.click(screen.getByRole("button", { name: "Yêu cầu bản sao dữ liệu của tôi" }));
    // Không xóa gì nên không có ô tích
    expect(screen.queryByRole("checkbox")).not.toBeInTheDocument();
    fireEvent.change(screen.getByLabelText(/Email của tài khoản/), {
      target: { value: "ten@congty.vn" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Gửi mã xác nhận" }));
    fireEvent.change(await screen.findByLabelText("Mã xác nhận"), { target: { value: "270419" } });

    expect(await screen.findByText("Đã nhận yêu cầu bản sao dữ liệu")).toBeInTheDocument();
    expect(screen.getByText(/chậm nhất ngày 03\/01\/2027/)).toBeInTheDocument();
  });
});
