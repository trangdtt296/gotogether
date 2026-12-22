// @vitest-environment node
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

/** Mọi file `page.tsx` trong thư mục cho trước (đệ quy). */
function pages(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    const path = join(dir, e.name);
    if (e.isDirectory()) return pages(path);
    return e.name === "page.tsx" ? [path] : [];
  });
}

/**
 * ADM-01 BR-06, ADM-23: mỗi trang quản trị phải gọi `requireScreen("ADM-xx")` để vai trò không được
 * xem màn này (gõ thẳng URL) bị chuyển về màn mặc định. Quên gọi thì test này báo.
 */
describe("trang trong (admin)", () => {
  const adminPages = pages(join(process.cwd(), "src/app/(admin)"));

  it("có ít nhất một trang", () => {
    expect(adminPages.length).toBeGreaterThan(0);
  });

  it.each(adminPages)("%s gọi requireScreen(", (file) => {
    expect(readFileSync(file, "utf8")).toMatch(/requireScreen\(\s*["']ADM-\d+["']/);
  });
});
