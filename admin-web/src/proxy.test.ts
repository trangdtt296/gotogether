import { NextRequest } from "next/server";
import { isPublicPath, proxy } from "./proxy";

const request = (path: string, cookie?: string) =>
  new NextRequest(`http://localhost:3000${path}`, {
    headers: cookie ? { cookie: `gt_admin_token=${cookie}` } : {},
  });

describe("proxy (chặn trang quản trị khi chưa đăng nhập)", () => {
  afterEach(() => vi.unstubAllEnvs());

  it("trang công khai và file tĩnh không cần phiên", () => {
    expect(isPublicPath("/login")).toBe(true);
    expect(isPublicPath("/delete-account")).toBe(true);
    expect(isPublicPath("/terms")).toBe(true);
    expect(isPublicPath("/sensitive-data-policy")).toBe(true);
    expect(isPublicPath("/join/K7M2QX")).toBe(true);
    expect(isPublicPath("/forgot-password")).toBe(true);
    expect(isPublicPath("/reset-password")).toBe(true);
    expect(isPublicPath("/favicon.ico")).toBe(true);
    expect(isPublicPath("/logo.svg")).toBe(true);
    expect(isPublicPath("/api/public/health")).toBe(true);
  });

  it("không bỏ qua đường dẫn chỉ trùng tiền tố hoặc có dấu chấm", () => {
    expect(isPublicPath("/login-history")).toBe(false);
    expect(isPublicPath("/users/an.nguyen@example.com")).toBe(false);
    expect(isPublicPath("/admins")).toBe(false);
    expect(isPublicPath("/apis")).toBe(false);
  });

  it("chưa có cookie phiên thì về /login kèm trang đang mở", async () => {
    vi.stubEnv("AUTH_BYPASS", "false");
    const res = await proxy(request("/admins?x=1"));
    expect(res.headers.get("location")).toBe("http://localhost:3000/login?next=%2Fadmins");
  });

  it("có cookie phiên thì cho qua", async () => {
    vi.stubEnv("AUTH_BYPASS", "false");
    expect((await proxy(request("/admins", "abc"))).headers.get("location")).toBeNull();
  });

  it("AUTH_BYPASS chỉ có tác dụng khi không phải bản build prod", async () => {
    vi.stubEnv("AUTH_BYPASS", "true");
    expect((await proxy(request("/admins"))).headers.get("location")).toBeNull();
    vi.stubEnv("NODE_ENV", "production");
    expect((await proxy(request("/admins"))).headers.get("location")).toContain("/login");
  });
});
