import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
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
  stampIcons: [
    { id: 21, key: "bowl", name: "Tô mì", imageUrl: null, enabled: true },
    { id: 22, key: "coffee", name: "Cà phê", imageUrl: null, enabled: true },
  ],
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

  it("AT-03 (ADM-04): đã lên lịch thì khóa hình tem, hình đang dùng dù đã tắt vẫn hiện", async () => {
    const old = { id: 30, key: "u-1", name: "Thuyền thúng", imageUrl: null, enabled: false };
    renderEditor({ ...mission, stampIcon: old });

    const chosen = await screen.findByRole("radio", { name: "Thuyền thúng (đã tắt)" });
    expect(chosen).toBeChecked();
    for (const name of ["Thuyền thúng (đã tắt)", "Theo độ khó", "Tô mì"]) {
      expect(screen.getByRole("radio", { name })).toBeDisabled();
    }
  });

  it("AT-04 (ADM-04): mặc định theo độ khó; chọn hình thì xem trước và gửi khi lưu", async () => {
    let body: { stampIconId?: number | null } | undefined;
    renderEditor({ ...mission, rulesLocked: false, status: "DRAFT" });
    server.use(
      http.put("*/admin/missions/7", async ({ request }) => {
        body = (await request.json()) as typeof body;
        return HttpResponse.json(mission);
      }),
    );
    expect(await screen.findByRole("radio", { name: "Theo độ khó" })).toBeChecked();

    fireEvent.click(screen.getByRole("radio", { name: "Cà phê" }));
    fireEvent.click(screen.getByRole("radio", { name: /^Khó/ }));
    const preview = screen.getByRole("img", { name: "Xem trước tem Khó" });
    expect(preview.querySelector("image")).toHaveAttribute("href", "/stamps/coffee.svg");

    fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
    await waitFor(() => expect(body?.stampIconId).toBe(22));
  });

  function renderNew(cities: { id: number; name: string }[]) {
    server.use(
      http.get("*/admin/missions/options", () => HttpResponse.json(options)),
      http.get("*/admin/cities", () => HttpResponse.json(cities)),
      http.get("*/admin/cities/:id", ({ params }) =>
        HttpResponse.json({ id: Number(params.id), name: "", boundary: null }),
      ),
    );
    render(
      <QueryClientProvider
        client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}
      >
        <MissionEditorScreen />
      </QueryClientProvider>,
    );
  }

  it("AT-06 (ADM-04): tạo mới thì chọn sẵn thành phố đầu tiên, có bản đồ ngay, form vẫn sạch", async () => {
    renderNew([
      { id: 2, name: "Đà Nẵng" },
      { id: 1, name: "Hà Nội" },
    ]);

    expect(await screen.findByTestId("map")).toBeInTheDocument();
    expect(screen.getByRole("combobox", { name: /Thành phố/ })).toHaveTextContent("Đà Nẵng");
    // Chưa nhập gì thì rời trang không bị hỏi
    const leave = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(leave);
    expect(leave.defaultPrevented).toBe(false);
  });

  it("AT-07 (ADM-04): chưa có thành phố nào thì không có bản đồ và nói rõ lý do", async () => {
    renderNew([]);

    expect(await screen.findByText("Chưa có thành phố nào.")).toBeInTheDocument();
    expect(screen.queryByTestId("map")).not.toBeInTheDocument();
  });

  it("AT-06 (ADM-04): sửa nhiệm vụ thì giữ thành phố của nhiệm vụ", async () => {
    renderEditor({ ...mission, rulesLocked: false, status: "DRAFT" });
    server.use(
      http.get("*/admin/cities", () =>
        HttpResponse.json([
          { id: 2, name: "Đà Nẵng" },
          { id: 1, name: "Hà Nội" },
        ]),
      ),
    );

    const select = await screen.findByRole("combobox", { name: /Thành phố/ });
    await waitFor(() => expect(select).toHaveTextContent("Hà Nội"));
  });

  it("AT-08 (ADM-04): form nhắc soạn nhiệm vụ làm xong ở một nơi với một ảnh", async () => {
    renderNew([{ id: 1, name: "Hà Nội" }]);

    expect(
      await screen.findByText(/Nhóm chỉ check-in và chụp một ảnh cho mỗi nhiệm vụ/),
    ).toBeInTheDocument();
  });
});
