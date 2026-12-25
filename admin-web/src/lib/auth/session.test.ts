import { http, HttpResponse } from "msw";
import { serverEnv } from "@/lib/server-env";
import { SERVER_UNAVAILABLE } from "@/lib/server-unavailable";
import { server } from "@/test/msw/server";

vi.mock("next/headers", () => ({
  cookies: async () => ({ get: () => ({ value: "token" }) }),
  headers: async () => new Headers(),
}));
vi.mock("next/navigation", () => ({
  redirect: (url: string) => {
    throw new Error(`redirect ${url}`);
  },
}));

const respond = (response: () => Response) =>
  server.use(http.get(`${serverEnv().apiBaseUrl}/admin/me`, response));

describe("requireSession (ADM-01 BR-05)", () => {
  beforeEach(() => void vi.resetModules());

  it("hết phiên thì về trang đăng nhập", async () => {
    respond(() => HttpResponse.json({}, { status: 401 }));
    const { requireSession } = await import("./session");
    await expect(requireSession()).rejects.toThrow("redirect /login");
  });

  it.each([
    ["máy chủ lỗi", () => new HttpResponse(null, { status: 502 })],
    ["không kết nối được", () => HttpResponse.error()],
  ])("%s thì không đăng xuất, báo máy chủ chưa sẵn sàng", async (_name, response) => {
    respond(response);
    const { requireSession } = await import("./session");
    await expect(requireSession()).rejects.toMatchObject({ digest: SERVER_UNAVAILABLE });
  });
});
