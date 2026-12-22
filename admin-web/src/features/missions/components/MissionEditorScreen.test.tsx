import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render, screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { MissionEditorScreen } from "./MissionEditorScreen";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn(), back: vi.fn() }),
  usePathname: () => "/missions/7",
}));
vi.mock("next/dynamic", () => ({ default: () => () => <div data-testid="map" /> }));

const options = {
  defaultRadiusM: 100,
  minRadiusM: 30,
  maxRadiusM: 500,
  pointsEasy: 1,
  pointsMedium: 2,
  pointsHard: 3,
};
const mission = {
  id: 7,
  code: "HN-0007",
  title: "Cà phê trứng",
  description: "Uống một ly cà phê trứng",
  cityId: 1,
  cityName: "Hà Nội",
  type: "SINGLE_POINT",
  latitude: 21.03,
  longitude: 105.85,
  radiusM: 100,
  address: "Giảng, Hoàn Kiếm",
  difficulty: "EASY",
  status: "READY",
  rulesLocked: true,
};

function renderEditor(detail: object) {
  server.use(
    http.get("*/admin/missions/options", () => HttpResponse.json(options)),
    http.get("*/admin/missions/7", () => HttpResponse.json(detail)),
    http.get("*/admin/cities", () => HttpResponse.json([{ id: 1, name: "Hà Nội" }])),
    http.get("*/admin/cities/1", () =>
      HttpResponse.json({ id: 1, name: "Hà Nội", boundary: null }),
    ),
  );
  return render(
    <QueryClientProvider
      client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}
    >
      <MissionEditorScreen missionId={7} />
    </QueryClientProvider>,
  );
}

describe("MissionEditorScreen (ADM-04)", () => {
  it("AT-02 (ADM-04): nhiệm vụ đang phát hành thì không sửa được loại, địa điểm, bán kính, độ khó", async () => {
    renderEditor(mission);

    expect(await screen.findAllByText(/đã lên lịch hoặc đã phát hành/)).not.toHaveLength(0);
    for (const name of ["Một điểm", "Tự do trong thành phố", /^Dễ/, /^Vừa/, /^Khó/]) {
      expect(screen.getByRole("radio", { name })).toBeDisabled();
    }
    // Tên và mô tả vẫn sửa được (BR-03, A2)
    expect(screen.getByDisplayValue("Cà phê trứng")).toBeEnabled();
    expect(screen.getByDisplayValue("Uống một ly cà phê trứng")).toBeEnabled();
    // Chỉ có một nút lưu
    expect(screen.queryByRole("button", { name: /Lưu nháp/ })).not.toBeInTheDocument();
  });

  it("BR-03 (ADM-04): nhiệm vụ chưa lên lịch thì sửa được độ khó và loại", async () => {
    renderEditor({ ...mission, rulesLocked: false, status: "DRAFT" });

    await screen.findByDisplayValue("Cà phê trứng");

    expect(screen.getByRole("radio", { name: "Một điểm" })).toBeEnabled();
    expect(screen.getByRole("radio", { name: /^Khó/ })).toBeEnabled();
  });
});
