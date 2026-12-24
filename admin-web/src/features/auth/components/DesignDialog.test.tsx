import { fireEvent, render, screen, within } from "@testing-library/react";
import { DESIGN_INIT_SCRIPT } from "@/lib/design/design-init-script";
import { DesignDialog } from "./DesignDialog";

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);

const html = document.documentElement;
/** Giả lập tải lại trang: thuộc tính mất, script đầu trang chạy lại. */
const reload = () => {
  delete html.dataset.design;
  new Function(DESIGN_INIT_SCRIPT)();
};

describe("DesignDialog (ADM-01 A5)", () => {
  beforeEach(() => {
    localStorage.clear();
    delete html.dataset.design;
  });

  it("có 3 bộ nền sáng, 3 bộ nền tối, mặc định Cam nắng", () => {
    render(<DesignDialog onClose={() => {}} />);
    expect(screen.getAllByRole("radio")).toHaveLength(6);
    for (const group of ["Nền sáng", "Nền tối"]) {
      const region = screen.getByRole("region", { name: group });
      expect(within(region).getAllByRole("radio")).toHaveLength(3);
    }
    expect(screen.getByRole("radio", { name: "Cam nắng" })).toBeChecked();
  });

  it("chọn bộ khác thì đổi ngay và còn sau khi tải lại trang", () => {
    render(<DesignDialog onClose={() => {}} />);
    fireEvent.click(screen.getByRole("radio", { name: "Tím neon" }));
    expect(html.dataset.design).toBe("violet");
    expect(screen.getByRole("radio", { name: "Tím neon" })).toBeChecked();
    reload();
    expect(html.dataset.design).toBe("violet");
  });

  it("giá trị lưu không hợp lệ thì dùng bộ mặc định", () => {
    localStorage.setItem("gt-admin-design", "khong-co");
    reload();
    expect(html.dataset.design).toBeUndefined();
  });
});
