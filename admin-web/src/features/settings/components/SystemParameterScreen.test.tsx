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
];

function renderScreen() {
  server.use(
    http.get("*/admin/system-parameters", () =>
      HttpResponse.json({ parameters, reservedUsernames: [], bannedWords: [] }),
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
