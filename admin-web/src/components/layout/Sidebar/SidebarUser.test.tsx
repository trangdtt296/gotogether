import { render, screen } from "@testing-library/react";
import { SessionProvider } from "@/lib/auth/session-context";
import { initialsOf, SidebarUser } from "./SidebarUser";

describe("SidebarUser", () => {
  it("hiện vai trò và email của phiên", () => {
    render(
      <SessionProvider session={{ email: "kiemduyet@gotogether.vn", role: "MODERATOR" }}>
        <SidebarUser />
      </SessionProvider>,
    );
    expect(screen.getByText("Kiểm duyệt")).toBeInTheDocument();
    expect(screen.getByText("kiemduyet@gotogether.vn")).toBeInTheDocument();
    expect(screen.getByText("KI")).toBeInTheDocument();
  });

  it("chữ viết tắt lấy 2 chữ đầu của tên", () => {
    expect(initialsOf("Nguyễn An")).toBe("NA");
    expect(initialsOf("an.nguyen@gotogether.vn")).toBe("AN");
  });
});
