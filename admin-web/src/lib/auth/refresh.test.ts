// @vitest-environment node
import { delay } from "msw";
import { http, HttpResponse } from "msw/http";
import { backendUrl, server } from "@/test/msw/server";
import { refreshAdminToken } from "./refresh";

const URL = backendUrl("/auth/admin/refresh");

describe("refreshAdminToken", () => {
  afterEach(() => vi.restoreAllMocks());

  it("backend không trả lời trong 10 giây thì unavailable, không coi là hết phiên", async () => {
    const realTimeout = AbortSignal.timeout.bind(AbortSignal);
    const timeout = vi.spyOn(AbortSignal, "timeout").mockImplementation(() => realTimeout(30));
    server.use(
      http.post(URL, async () => {
        await delay("infinite");
        return HttpResponse.json({});
      }),
    );
    expect(await refreshAdminToken("r")).toEqual({ status: "unavailable" });
    expect(timeout).toHaveBeenCalledWith(10_000);
  });

  it("mất kết nối hoặc 5xx thì unavailable; 401 thì expired", async () => {
    server.use(http.post(URL, () => HttpResponse.error()));
    expect(await refreshAdminToken("r")).toEqual({ status: "unavailable" });
    server.use(http.post(URL, () => HttpResponse.json({}, { status: 503 })));
    expect(await refreshAdminToken("r")).toEqual({ status: "unavailable" });
    server.use(http.post(URL, () => HttpResponse.json({}, { status: 401 })));
    expect(await refreshAdminToken("r")).toEqual({ status: "expired" });
  });
});
