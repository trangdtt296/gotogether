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
    expect(isPublicPath("/data-export")).toBe(true);
    expect(isPublicPath("/terms")).toBe(true);
    expect(isPublicPath("/sensitive-data-policy")).toBe(true);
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

  it("ADM-01 BR-05: chưa có cookie phiên thì về /login kèm trang đang mở, giữ bộ lọc và số trang", async () => {
    vi.stubEnv("AUTH_BYPASS", "false");
    const res = await proxy(request("/users?q=an&page=2"));
    expect(res.headers.get("location")).toBe(
      "http://localhost:3000/login?next=%2Fusers%3Fq%3Dan%26page%3D2",
    );
  });

  it("có cookie phiên thì cho qua", async () => {
    vi.stubEnv("AUTH_BYPASS", "false");
    expect((await proxy(request("/admins", "abc"))).headers.get("location")).toBeNull();
  });

  it("trang công khai và trang quản trị đều có CSP, mỗi lượt tải một nonce", async () => {
    vi.stubEnv("AUTH_BYPASS", "false");
    const csp = async (req: NextRequest) =>
      (await proxy(req)).headers.get("content-security-policy") ?? "";
    const login = await csp(request("/login"));
    const admins = await csp(request("/admins", "abc"));
    for (const value of [login, admins]) {
      expect(value).toContain("frame-ancestors 'none'");
      expect(value).toMatch(/script-src 'self' 'nonce-[^']+' 'strict-dynamic';/);
    }
    expect(login).not.toBe(admins);
  });

  it("AUTH_BYPASS chỉ có tác dụng khi không phải bản build prod", async () => {
    vi.stubEnv("AUTH_BYPASS", "true");
    expect((await proxy(request("/admins"))).headers.get("location")).toBeNull();
    vi.stubEnv("NODE_ENV", "production");
    expect((await proxy(request("/admins"))).headers.get("location")).toContain("/login");
  });
});
