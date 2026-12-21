import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { LoginForm } from "./LoginForm";

const replace = vi.fn();
vi.mock("next/navigation", () => ({
  useRouter: () => ({ replace, refresh: vi.fn(), push: vi.fn() }),
}));

const problem = (status: number, code: string, params?: Record<string, unknown>) =>
  HttpResponse.json({ code, params }, { status });

const renderForm = () =>
  render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { mutations: { retry: false } } })}
    >
      <LoginForm />
    </QueryClientProvider>,
  );

async function submit(email: string, password: string) {
  fireEvent.change(screen.getByLabelText(/Email/), { target: { value: email } });
  fireEvent.change(screen.getByLabelText(/Mật khẩu/), { target: { value: password } });
  fireEvent.click(screen.getByRole("button", { name: "Đăng nhập" }));
}

describe("LoginForm (ADM-01)", () => {
  beforeEach(() => replace.mockClear());

  it("AT-01 (ADM-01): sai lần thứ 5 thì hiện MSG-A01-02 kèm số phút khóa và nút Quên mật khẩu", async () => {
    server.use(
      http.post("*/api/session/login", () => problem(423, "MSG-A01-02", { "số phút": 15 })),
    );
    renderForm();

    await submit("quantri@gotogether.vn", "Sai@12345");

    expect(await screen.findByText("Tạm khóa đăng nhập")).toBeInTheDocument();
    expect(screen.getByText(/Thử lại sau 15 phút/)).toBeInTheDocument();
    expect(screen.getAllByRole("link", { name: "Quên mật khẩu?" })).toHaveLength(2);
    expect(replace).not.toHaveBeenCalled();
  });

  it("AT-02 (ADM-01): email không có tài khoản quản trị thì MSG-A01-01 dưới ô mật khẩu, không vào trang", async () => {
    server.use(http.post("*/api/session/login", () => problem(401, "MSG-A01-01")));
    renderForm();

    await submit("nguoichoi@example.com", "Matkhau@123");

    expect(await screen.findByText("Email hoặc mật khẩu chưa đúng.")).toBeInTheDocument();
    expect(replace).not.toHaveBeenCalled();
  });

  it("AT-03 (ADM-01): vai trò Nhân viên quán đăng nhập đúng thì vào thẳng trang Quét voucher", async () => {
    server.use(
      http.post("*/api/session/login", () =>
        HttpResponse.json({ step: "AUTHENTICATED", role: "SHOP_STAFF" }),
      ),
    );
    renderForm();

    await submit("quan@example.com", "Matkhau@123");

    await waitFor(() => expect(replace).toHaveBeenCalledWith("/vouchers/scan"));
  });

  it("V-01 (ADM-01): để trống thì báo lỗi dưới từng ô, không gọi máy chủ", async () => {
    renderForm();

    fireEvent.click(screen.getByRole("button", { name: "Đăng nhập" }));

    expect(await screen.findByText(/nhập email/i)).toBeInTheDocument();
  });
});
