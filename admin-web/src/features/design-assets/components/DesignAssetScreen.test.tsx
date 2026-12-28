import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { Providers } from "@/app/providers";
import { clearToasts } from "@/components/ui";
import { requireMsg } from "@/lib/messages";
import { server } from "@/test/msw/server";
import { DesignAssetScreen } from "./DesignAssetScreen";

afterEach(clearToasts);

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
URL.createObjectURL = vi.fn(() => "blob:poster");
URL.revokeObjectURL = vi.fn();

let url = "";
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => "/assets",
  useSearchParams: () => new URLSearchParams(url),
}));

const basic = {
  id: 1,
  name: "Cơ bản",
  builtIn: true,
  textTone: "DARK",
  backgroundPortraitUrl: null,
  backgroundSquareUrl: null,
  enabled: true,
  createdAt: "2026-12-01T00:00:00Z",
};
const night = {
  ...basic,
  id: 2,
  name: "Đêm phố",
  builtIn: false,
  textTone: "LIGHT",
  backgroundPortraitUrl: "https://img.test/a.png",
  backgroundSquareUrl: "https://img.test/b.png",
  enabled: false,
};
const pathfinder = {
  id: 7,
  code: "PATHFINDER",
  builtIn: true,
  name: "Người dẫn đường",
  description: "Có 5 đề xuất nhiệm vụ được duyệt",
  ruleType: "APPROVED_PROPOSALS",
  threshold: 5,
  thresholdEditable: true,
  enabled: true,
  awardedCount: 12,
};
const fullSeason = {
  ...pathfinder,
  id: 8,
  code: "FULL_SEASON",
  name: "Đủ mùa",
  description: "Có tem tất cả các tuần của 1 mùa",
  ruleType: "FULL_SEASON_WEEKS",
  threshold: 12,
  thresholdEditable: false,
};

const bowl = {
  id: 21,
  key: "bowl",
  name: "Tô mì",
  builtIn: true,
  imageUrl: null,
  enabled: true,
  missionCount: 3,
  createdAt: "2026-12-28T00:00:00Z",
};
const boat = {
  ...bowl,
  id: 22,
  key: "u-1",
  name: "Thuyền thúng",
  builtIn: false,
  imageUrl: "https://img.test/boat.png",
  enabled: false,
  missionCount: 0,
};

function renderScreen(templates: object[] = [basic, night]) {
  server.use(
    http.get("*/api/admin/poster-templates", () => HttpResponse.json(templates)),
    http.get("*/api/admin/stamp-icons", () => HttpResponse.json([bowl, boat])),
    http.get("*/api/admin/badges", () => HttpResponse.json([pathfinder, fullSeason])),
  );
  render(
    <Providers>
      <DesignAssetScreen />
    </Providers>,
  );
}

/** Đầu tệp PNG có đúng chữ ký và kích thước. */
function png(width: number, height: number, size = 100) {
  const bytes = new Uint8Array(size);
  bytes.set([0x89, 0x50, 0x4e, 0x47]);
  const view = new DataView(bytes.buffer);
  view.setUint32(16, width);
  view.setUint32(20, height);
  return new File([bytes], `${width}x${height}.png`, { type: "image/png" });
}

const choose = (label: string, file: File) =>
  fireEvent.change(screen.getByLabelText(label), { target: { files: [file] } });

beforeEach(() => {
  url = "";
});

test("AT-01 (ADM-20): tắt mẫu Cơ bản cuối cùng thì không cho, hiện cảnh báo MSG-A20-02", async () => {
  server.use(
    http.put("*/api/admin/poster-templates/1/enabled", () =>
      HttpResponse.json({ status: 409, code: "MSG-A20-02" }, { status: 409 }),
    ),
  );
  renderScreen([basic]);
  const card = await screen.findByRole("listitem", { name: "Cơ bản" });
  fireEvent.click(within(card).getByRole("switch", { name: "Dùng trên app" }));

  expect(await screen.findByText(requireMsg("MSG-A20-02").body)).toBeInTheDocument();
  expect(within(card).getByRole("switch")).toBeChecked();
});

test("AC-01 (ADM-20): tải ảnh nền 2 khổ, xem trước rồi lưu", async () => {
  // File của jsdom không đọc lại được qua Request nên kiểm tra lúc ghép biểu mẫu
  const append = vi.spyOn(FormData.prototype, "append");
  server.use(
    http.post("*/api/admin/poster-templates", () =>
      HttpResponse.json({ ...night, name: "Biển xanh" }, { status: 201 }),
    ),
  );
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm mẫu" }));
  fireEvent.change(screen.getByRole("textbox", { name: /Tên mẫu/ }), {
    target: { value: " Biển xanh " },
  });
  choose("Ảnh nền khổ 9:16", png(1080, 1920));
  choose("Ảnh nền khổ 1:1", png(1080, 1080));
  expect(await screen.findByText("1080x1920.png")).toBeInTheDocument();
  expect(await screen.findByText("1080x1080.png")).toBeInTheDocument();
  expect(
    screen.getByRole("img", { name: "Xem trước khổ 9:16" }).querySelector("img"),
  ).toHaveAttribute("src", "blob:poster");
  fireEvent.click(screen.getByRole("radio", { name: /Chữ sáng/ }));
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));

  expect(await screen.findByText("Đã lưu Biển xanh.")).toBeInTheDocument();
  await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  expect(Object.fromEntries(append.mock.calls)).toMatchObject({
    name: "Biển xanh",
    textTone: "LIGHT",
    portrait: { name: "1080x1920.png" },
    square: { name: "1080x1080.png" },
  });
});

test("V-01 (ADM-20): sai định dạng, dung lượng hoặc khung thì MSG-A20-01, không gửi", async () => {
  const post = vi.fn();
  server.use(http.post("*/api/admin/poster-templates", post));
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm mẫu" }));

  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  expect(screen.getAllByText("Chọn ảnh nền.")).toHaveLength(2);
  expect(screen.getByText("Nhập tên mẫu.")).toBeInTheDocument();

  const jpg = new File([new Uint8Array(100)], "a.png", { type: "image/png" });
  for (const file of [jpg, png(1080, 1080), png(1080, 1920, 5 * 1024 * 1024 + 1)]) {
    choose("Ảnh nền khổ 9:16", file);
    expect(await screen.findByText(requireMsg("MSG-A20-01").body)).toBeInTheDocument();
    choose("Ảnh nền khổ 9:16", png(1080, 1920));
    await waitFor(() =>
      expect(screen.queryByText(requireMsg("MSG-A20-01").body)).not.toBeInTheDocument(),
    );
  }
  expect(post).not.toHaveBeenCalled();
});

test("ADM-20: mẫu có sẵn không có nút Sửa; mẫu tải lên chỉ sửa tên, màu chữ", async () => {
  let body: unknown;
  server.use(
    http.put("*/api/admin/poster-templates/2", async ({ request }) => {
      body = await request.json();
      return HttpResponse.json(night);
    }),
  );
  renderScreen();
  const card = await screen.findByRole("listitem", { name: "Cơ bản" });
  expect(within(card).queryByRole("button", { name: "Sửa" })).not.toBeInTheDocument();
  fireEvent.click(screen.getByRole("button", { name: "Sửa" }));
  expect(screen.queryByLabelText("Ảnh nền khổ 9:16")).not.toBeInTheDocument();
  fireEvent.click(screen.getByRole("radio", { name: /Chữ tối/ }));
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  await waitFor(() => expect(body).toEqual({ name: "Đêm phố", textTone: "DARK" }));
});

test("BR-04 (ADM-20): đổi ngưỡng huy hiệu, nhắc sửa mô tả, tắt thì báo hệ quả", async () => {
  url = "tab=badges";
  let body: unknown;
  server.use(
    http.put("*/api/admin/badges/7", async ({ request }) => {
      body = await request.json();
      return HttpResponse.json(pathfinder);
    }),
  );
  renderScreen();
  fireEvent.click(await screen.findByText("Người dẫn đường"));
  expect(screen.getByText("12 người đã nhận")).toBeInTheDocument();
  const threshold = screen.getByRole("spinbutton", { name: /Ngưỡng/ });

  fireEvent.change(threshold, { target: { value: "0" } });
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  expect(await screen.findByText("Ngưỡng từ 1 đến 999.")).toBeInTheDocument();

  fireEvent.change(threshold, { target: { value: "3" } });
  expect(await screen.findByText(/chưa nhắc tới ngưỡng mới \(3\)/)).toBeInTheDocument();
  fireEvent.change(screen.getByRole("textbox", { name: /Mô tả/ }), {
    target: { value: "Có 3 đề xuất được duyệt" },
  });
  await waitFor(() =>
    expect(screen.queryByText(/chưa nhắc tới ngưỡng mới/)).not.toBeInTheDocument(),
  );
  fireEvent.click(screen.getByRole("checkbox", { name: "Đang bật" }));
  expect(await screen.findByText(/ẩn khỏi Bộ sưu tập của người chưa đạt/)).toBeInTheDocument();
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  await waitFor(() =>
    expect(body).toEqual({
      name: "Người dẫn đường",
      description: "Có 3 đề xuất được duyệt",
      threshold: 3,
      enabled: false,
      stampIconId: null,
    }),
  );
});

test("ADM-20: huy hiệu Đủ mùa không sửa được ngưỡng (QĐ-74)", async () => {
  url = "tab=badges";
  renderScreen();
  fireEvent.click(await screen.findByText("Đủ mùa"));
  expect(screen.getByRole("spinbutton", { name: /Ngưỡng/ })).toHaveAttribute("readonly");
  expect(screen.getByText("Tính theo số tuần thật của từng mùa.")).toBeInTheDocument();
});

test("AT-02 (ADM-20): thêm hình tem, xem trước trên 3 loại dấu rồi lưu", async () => {
  url = "tab=stamps";
  const append = vi.spyOn(FormData.prototype, "append");
  append.mockClear();
  server.use(http.post("*/api/admin/stamp-icons", () => HttpResponse.json(boat, { status: 201 })));
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm hình" }));
  const dialog = await screen.findByRole("dialog");
  fireEvent.click(within(dialog).getByRole("button", { name: "Lưu" }));
  expect(within(dialog).getByText("Nhập tên hình.")).toBeInTheDocument();
  expect(within(dialog).getByText("Chọn hình.")).toBeInTheDocument();

  fireEvent.change(within(dialog).getByRole("textbox", { name: /Tên hình/ }), {
    target: { value: " Thuyền thúng " },
  });
  choose("Hình tem", png(512, 512));
  for (const name of ["Dễ", "Vừa", "Khó"]) {
    const stamp = await within(dialog).findByRole("img", { name: `Xem trước tem ${name}` });
    expect(stamp.querySelector("image")).toHaveAttribute("href", "blob:poster");
  }
  fireEvent.click(within(dialog).getByRole("button", { name: "Lưu" }));

  expect(await screen.findByText("Đã lưu Thuyền thúng.")).toBeInTheDocument();
  expect(Object.fromEntries(append.mock.calls)).toMatchObject({
    name: "Thuyền thúng",
    image: { name: "512x512.png" },
  });
});

test("AT-03 (ADM-20): tắt hình đang dùng; không có nút xóa", async () => {
  url = "tab=stamps";
  let body: unknown;
  server.use(
    http.put("*/api/admin/stamp-icons/21/enabled", async ({ request }) => {
      body = await request.json();
      return HttpResponse.json({ ...bowl, enabled: false });
    }),
  );
  renderScreen();
  const card = await screen.findByRole("listitem", { name: "Tô mì" });
  expect(within(card).getByText(/3 nhiệm vụ đang dùng/)).toBeInTheDocument();
  expect(within(card).queryByRole("button", { name: "Sửa" })).not.toBeInTheDocument();
  expect(screen.queryByRole("button", { name: /Xóa/ })).not.toBeInTheDocument();
  fireEvent.click(within(card).getByRole("switch"));
  await waitFor(() => expect(body).toEqual({ enabled: false }));
});

test("AT-04 (ADM-20): sai kích thước thì MSG-A20-01, nền không trong suốt thì MSG-A20-04", async () => {
  url = "tab=stamps";
  server.use(
    http.post("*/api/admin/stamp-icons", () =>
      HttpResponse.json({ status: 400, code: "MSG-A20-04" }, { status: 400 }),
    ),
  );
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm hình" }));
  fireEvent.change(screen.getByRole("textbox", { name: /Tên hình/ }), { target: { value: "Ảnh" } });
  for (const file of [png(512, 511), png(512, 512, 1024 * 1024 + 1)]) {
    choose("Hình tem", file);
    expect(await screen.findByText(requireMsg("MSG-A20-01").body)).toBeInTheDocument();
  }
  choose("Hình tem", png(512, 512));
  expect(await screen.findByText("512x512.png")).toBeInTheDocument();
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  expect(await screen.findByText(requireMsg("MSG-A20-04").body)).toBeInTheDocument();
});

test("AT-05 (ADM-20): thêm huy hiệu, chọn điều kiện và hình đang bật", async () => {
  url = "tab=badges";
  let body: unknown;
  server.use(
    http.post("*/api/admin/badges", async ({ request }) => {
      body = await request.json();
      return HttpResponse.json({ ...pathfinder, id: 9, name: "Sành ăn" }, { status: 201 });
    }),
  );
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm huy hiệu" }));
  const drawer = await screen.findByRole("dialog");
  // Hình đã tắt không có trong danh sách; không có lựa chọn bỏ trống
  fireEvent.click(await within(drawer).findByRole("radio", { name: "Tô mì" }));
  expect(within(drawer).getAllByRole("radio")).toHaveLength(1);

  fireEvent.change(within(drawer).getByRole("textbox", { name: /Tên huy hiệu/ }), {
    target: { value: "Sành ăn" },
  });
  fireEvent.change(within(drawer).getByRole("textbox", { name: /Mô tả/ }), {
    target: { value: "Có 4 tem" },
  });
  fireEvent.change(within(drawer).getByRole("spinbutton", { name: /Ngưỡng/ }), {
    target: { value: "4" },
  });
  fireEvent.click(within(drawer).getByRole("button", { name: "Lưu" }));
  expect(await within(drawer).findByText("Chọn điều kiện.")).toBeInTheDocument();
  fireEvent.keyDown(within(drawer).getByRole("combobox", { name: /Điều kiện/ }), { key: "Enter" });
  fireEvent.click(await screen.findByRole("option", { name: "Số tem" }));
  fireEvent.click(within(drawer).getByRole("button", { name: "Lưu" }));

  await waitFor(() =>
    expect(body).toEqual({
      name: "Sành ăn",
      description: "Có 4 tem",
      ruleType: "STAMP_COUNT",
      threshold: 4,
      stampIconId: 21,
    }),
  );
  expect(await screen.findByText("Đã lưu Sành ăn.")).toBeInTheDocument();
});

test("AT-06 (ADM-20): thêm huy hiệu mà chưa chọn hình thì báo lỗi, không gửi", async () => {
  url = "tab=badges";
  renderScreen();
  fireEvent.click(await screen.findByRole("button", { name: "Thêm huy hiệu" }));
  const drawer = await screen.findByRole("dialog");
  fireEvent.change(within(drawer).getByRole("textbox", { name: /Tên huy hiệu/ }), {
    target: { value: "Sành ăn" },
  });
  fireEvent.change(within(drawer).getByRole("textbox", { name: /Mô tả/ }), {
    target: { value: "Có 1 tem" },
  });
  fireEvent.keyDown(within(drawer).getByRole("combobox", { name: /Điều kiện/ }), { key: "Enter" });
  fireEvent.click(await screen.findByRole("option", { name: "Số tem" }));
  fireEvent.click(within(drawer).getByRole("button", { name: "Lưu" }));
  expect(await within(drawer).findByText("Chọn hình huy hiệu.")).toBeInTheDocument();
});

test("AT-07 (ADM-20): huy hiệu có sẵn đổi được hình, hoặc giữ biểu tượng có sẵn", async () => {
  url = "tab=badges";
  let body: { stampIconId?: number | null } | undefined;
  server.use(
    http.put("*/api/admin/badges/7", async ({ request }) => {
      body = (await request.json()) as typeof body;
      return HttpResponse.json(pathfinder);
    }),
  );
  renderScreen();
  fireEvent.click(await screen.findByText("Người dẫn đường"));
  expect(await screen.findByRole("radio", { name: "Mặc định" })).toBeChecked();
  fireEvent.click(screen.getByRole("radio", { name: "Tô mì" }));
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
  await waitFor(() => expect(body?.stampIconId).toBe(21));
});
