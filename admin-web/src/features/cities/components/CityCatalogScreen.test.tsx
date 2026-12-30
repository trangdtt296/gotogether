import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { SessionProvider } from "@/lib/auth/session-context";
import { server } from "@/test/msw/server";
import { openUrl, useTestSearchParams } from "@/test/search-params";
import { CityCatalogScreen } from "./CityCatalogScreen";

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
  usePathname: () => "/catalog/cities",
  useSearchParams: () => useTestSearchParams(),
}));
vi.mock("next/dynamic", () => ({ default: () => () => <div data-testid="map" /> }));

const city = (id: number, name: string, groupCount: number, deletable: boolean) => ({
  id,
  code: `C${id}`,
  name,
  provinceCode: null,
  provinceName: null,
  missionCount: groupCount,
  groupCount,
  deletable,
});

afterEach(() => openUrl("/"));

describe("CityCatalogScreen (ADM-18)", () => {
  it("AT-01 (ADM-18): Hà Nội có 40 nhóm thì dòng Hà Nội không có nút Xóa, thành phố trống thì có", async () => {
    server.use(
      http.get("*/admin/cities", () =>
        HttpResponse.json([city(1, "Hà Nội", 40, false), city(2, "Cần Thơ", 0, true)]),
      ),
      http.get("*/admin/cities/:id", () =>
        HttpResponse.json({ ...city(1, "Hà Nội", 40, false), boundary: null }),
      ),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <SessionProvider session={{ email: "a@gotogether.vn", role: "ADMIN" }}>
          <CityCatalogScreen />
        </SessionProvider>
      </QueryClientProvider>,
    );

    const hanoi = (await screen.findByText("Hà Nội", { selector: "td, td *" })).closest("tr")!;
    const canTho = screen.getByText("Cần Thơ", { selector: "td, td *" }).closest("tr")!;

    expect(hanoi.querySelector('[aria-label="Sửa"]')).not.toBeNull();
    expect(hanoi.querySelector('[aria-label="Xóa"]')).toBeNull();
    expect(canTho.querySelector('[aria-label="Xóa"]')).not.toBeNull();
  });

  it("A1 (ADM-18): thêm thành phố chỉ có mã và tỉnh / thành, bảng không có cột Tên", async () => {
    server.use(
      http.get("*/admin/cities", () => HttpResponse.json([])),
      http.get("*/admin/provinces", () => HttpResponse.json([])),
    );
    render(
      <QueryClientProvider client={new QueryClient()}>
        <SessionProvider session={{ email: "a@gotogether.vn", role: "ADMIN" }}>
          <CityCatalogScreen />
        </SessionProvider>
      </QueryClientProvider>,
    );
    fireEvent.click((await screen.findAllByRole("button", { name: "Thêm thành phố" }))[0]!);

    const form = (await screen.findByRole("dialog")).querySelector("form")!;
    const labels = [...form.querySelectorAll("label")].map((l) => l.textContent);
    expect(labels).toHaveLength(2);
    expect(labels.join()).not.toContain("Tên");
    expect(screen.queryByRole("columnheader", { name: /^Tên/, hidden: true })).toBeNull();
  });
});
