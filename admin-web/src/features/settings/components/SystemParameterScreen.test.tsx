import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { SystemParameterScreen } from "./SystemParameterScreen";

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
  usePathname: () => "/settings",
  useSearchParams: () => useTestSearchParams(),
}));

const parameters = [
  {
    key: "mission.default_radius_m",
    group: "MISSION",
    description: "Bán kính check-in mặc định (m)",
    type: "INT",
    value: "100",
    defaultValue: "100",
    min: 30,
    max: 500,
  },
  {
    key: "auth.password.max_failures",
    group: "AUTH",
    description: "Số lần sai mật khẩu tối đa trước khi khóa tạm (app và admin)",
    type: "INT",
    value: "5",
    defaultValue: "5",
    min: 3,
    max: 10,
  },
  {
    key: "auth.password.warn_from",
    group: "AUTH",
    description: "Từ lần sai thứ mấy thì báo số lần còn lại (APP-03 E2, MSG-03-05)",
    type: "INT",
    value: "3",
    defaultValue: "3",
    min: 1,
    max: 10,
    limitKey: "auth.password.max_failures",
    limitStrict: true,
  },
];

function renderScreen(items: object[] = parameters) {
  server.use(
    http.get("*/admin/system-parameters", () =>
      HttpResponse.json({ parameters: items, reservedUsernames: [], bannedWords: [] }),
    ),
  );
  render(
    <QueryClientProvider client={new QueryClient()}>
      <SystemParameterScreen />
    </QueryClientProvider>,
  );
}

afterEach(() => openUrl("/"));

describe("SystemParameterScreen (ADM-22)", () => {
  it("AT-02 (ADM-22): bán kính mặc định nhập 600 thì hiện MSG-A22-02 (30–500) và không lưu được", async () => {
    renderScreen();
    fireEvent.mouseDown(await screen.findByRole("tab", { name: /Nhiệm vụ/ }));

    fireEvent.change(await screen.findByLabelText("Bán kính check-in mặc định"), {
      target: { value: "600" },
    });

    expect(await screen.findByText("Giá trị phải trong khoảng 30–500.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Lưu" })).toBeDisabled();
  });

  it("AT-02 (ADM-22): giá trị trong khoảng thì không báo lỗi và bấm Lưu được", async () => {
    renderScreen();
    fireEvent.mouseDown(await screen.findByRole("tab", { name: /Nhiệm vụ/ }));

    fireEvent.change(await screen.findByLabelText("Bán kính check-in mặc định"), {
      target: { value: "120" },
    });

    expect(screen.queryByText("Giá trị phải trong khoảng 30–500.")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Lưu" })).toBeEnabled();
  });

  const MAX = "Số lần sai mật khẩu tối đa trước khi khóa tạm (app và admin)";
  const WARN = "Từ lần sai thứ mấy thì báo số lần còn lại";
  const type = (label: string, value: string) =>
    fireEvent.change(screen.getByLabelText(label), { target: { value } });

  it("AT-05 (ADM-22): khóa sau 3 lần mà lần thứ 9 mới báo thì hiện MSG-A22-11, không lưu được", async () => {
    renderScreen();
    await screen.findByLabelText(MAX);
    type(MAX, "3");
    type(WARN, "9");

    // Báo ở cả hai dòng của cặp
    expect(screen.getAllByText(`${WARN}: phải nhỏ hơn “${MAX}” (3).`)).toHaveLength(2);
    expect(screen.getByRole("button", { name: "Lưu" })).toBeDisabled();

    type(WARN, "2");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Lưu" })).toBeEnabled();
  });

  it("BR-08 (ADM-22): giá trị cũ đang lệch thì vẫn báo nhưng lưu được tham số khác", async () => {
    renderScreen(parameters.map((p) => (p.key.endsWith("warn_from") ? { ...p, value: "9" } : p)));
    expect(await screen.findAllByRole("alert")).toHaveLength(2);
    fireEvent.mouseDown(screen.getByRole("tab", { name: /Nhiệm vụ/ }));
    fireEvent.change(await screen.findByLabelText("Bán kính check-in mặc định"), {
      target: { value: "120" },
    });
    expect(screen.getByRole("button", { name: "Lưu" })).toBeEnabled();
  });

  it("Đổi tab thì URL đổi theo, mở lại link thì đúng tab", async () => {
    openUrl("/settings?tab=MISSION");
    renderScreen();
    expect(await screen.findByRole("tab", { name: /Nhiệm vụ/ })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    const other = screen.getAllByRole("tab").find((t) => t.ariaSelected !== "true")!;
    fireEvent.mouseDown(other);
    await waitFor(() => expect(other).toHaveAttribute("aria-selected", "true"));
    expect(new URLSearchParams(window.location.search).get("tab")).not.toBe("MISSION");
  });
});
