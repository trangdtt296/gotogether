import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { toast } from "@/components/ui";
import { server } from "@/test/msw/server";
import { CloneMissionDialog } from "./CloneMissionDialog";

vi.mock("@/components/ui", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/ui")>()),
  toast: vi.fn(),
}));

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);
Element.prototype.hasPointerCapture = () => false;
Element.prototype.setPointerCapture = () => {};
Element.prototype.releasePointerCapture = () => {};
Element.prototype.scrollIntoView = () => {};

const mission = {
  id: 7,
  code: "HN-0007",
  title: "Cà phê trứng",
  type: "SINGLE_POINT",
  cityId: 1,
} as never;
const cities = [
  { id: 1, name: "Hà Nội" },
  { id: 2, name: "Đà Nẵng" },
];

function renderDialog(onCloned = vi.fn()) {
  render(
    <QueryClientProvider client={new QueryClient()}>
      <CloneMissionDialog mission={mission} cities={cities} onClose={vi.fn()} onCloned={onCloned} />
    </QueryClientProvider>,
  );
  return onCloned;
}

async function choose(city: string) {
  fireEvent.keyDown(screen.getByRole("combobox"), { key: "ArrowDown" });
  fireEvent.click(await screen.findByRole("option", { name: new RegExp(city) }));
}

describe("CloneMissionDialog (ADM-03)", () => {
  it("AT-01 (ADM-03): nhân bản sang Đà Nẵng thì gửi thành phố đích và báo bản Nháp mới ở Đà Nẵng", async () => {
    let body: unknown;
    server.use(
      http.post("*/admin/missions/7/clone", async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ id: 9, code: "DN-0001", cityName: "Đà Nẵng", status: "DRAFT" });
      }),
    );
    const onCloned = renderDialog();
    expect(screen.getByText(/Sang thành phố khác thì cần chọn lại địa điểm/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Nhân bản" })).toBeDisabled();

    await choose("Đà Nẵng");
    fireEvent.click(screen.getByRole("button", { name: "Nhân bản" }));

    await waitFor(() => expect(onCloned).toHaveBeenCalled());
    expect(body).toEqual({ cityId: 2 });
    expect(toast).toHaveBeenCalledWith({
      tone: "success",
      title: "Đã tạo bản nháp DN-0001 ở Đà Nẵng.",
    });
  });

  it("AT-01b (ADM-03): chọn lại Hà Nội thì gửi chính thành phố hiện tại", async () => {
    let body: unknown;
    server.use(
      http.post("*/admin/missions/7/clone", async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ id: 10, code: "HN-0010", cityName: "Hà Nội", status: "DRAFT" });
      }),
    );
    const onCloned = renderDialog();

    await choose("Hà Nội");
    fireEvent.click(screen.getByRole("button", { name: "Nhân bản" }));

    await waitFor(() => expect(onCloned).toHaveBeenCalled());
    expect(body).toEqual({ cityId: 1 });
  });
});
