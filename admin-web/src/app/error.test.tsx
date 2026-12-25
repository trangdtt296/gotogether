import { render, screen } from "@testing-library/react";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import { waitForServer } from "@/lib/query/wait-for-server";
import { SERVER_UNAVAILABLE } from "@/lib/server-unavailable";
import ErrorPage from "./error";

vi.mock("@/lib/query/wait-for-server", () => ({
  waitForServer: vi.fn(() => new Promise<boolean>(() => {})),
}));

afterEach(() => {
  clearToasts();
  vi.mocked(waitForServer).mockClear();
});

const show = (digest?: string) =>
  render(
    <Providers>
      <ErrorPage error={Object.assign(new Error("x"), { digest })} />
    </Providers>,
  );

describe("Trang lỗi chung", () => {
  it("máy chủ đang khởi động: toast MSG-A01-06, tự chờ máy chủ", async () => {
    show(SERVER_UNAVAILABLE);
    expect(await screen.findByText("Hệ thống đang bận")).toBeInTheDocument();
    expect(screen.getByText("Chưa tải được dữ liệu")).toBeInTheDocument();
    expect(waitForServer).toHaveBeenCalledOnce();
  });

  it("lỗi khác thì không tự tải lại, tránh lặp vô hạn", () => {
    show("123");
    expect(screen.getByText("Chưa tải được dữ liệu")).toBeInTheDocument();
    expect(waitForServer).not.toHaveBeenCalled();
  });
});
