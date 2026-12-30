// @vitest-environment node
import { delay } from "msw";
import { http, HttpResponse } from "msw/http";
import { NextRequest } from "next/server";
import { ADMIN_REFRESH_COOKIE, ADMIN_TOKEN_COOKIE } from "@/lib/auth/session-config";
import { backendUrl, server } from "@/test/msw/server";
import { forward } from "./forward";

const WEB = "http://localhost:3000";

function request(
  path: string,
  init: { method?: string; headers?: Record<string, string>; body?: string } = {},
) {
  return new NextRequest(`${WEB}/api${path}`, {
    method: init.method ?? "GET",
    headers: { host: "localhost:3000", ...init.headers },
    body: init.body,
  });
}

const segments = (path: string) => path.split("?")[0]!.split("/").filter(Boolean);

describe("BFF forward", () => {
  it("gắn token từ cookie httpOnly, giữ query, trả nguyên body và mã HTTP", async () => {
    let auth: string | null = null;
    let query = "";
    server.use(
      http.get(backendUrl("/admin/users"), ({ request: r }) => {
        auth = r.headers.get("authorization");
        query = new URL(r.url).search;
        return HttpResponse.json(
          { items: [] },
          {
            headers: {
              "x-request-id": "req-1",
              "content-disposition": "attachment; filename=a.csv",
            },
          },
        );
      }),
    );

    const res = await forward(
      request("/admin/users?page=2&size=20", {
        headers: { cookie: `${ADMIN_TOKEN_COOKIE}=tok-1` },
      }),
      segments("/admin/users"),
    );

    expect(res.status).toBe(200);
    expect(await res.json()).toEqual({ items: [] });
    expect(res.headers.get("x-request-id")).toBe("req-1");
    expect(res.headers.get("content-disposition")).toBe("attachment; filename=a.csv");
    expect(auth).toBe("Bearer tok-1");
    expect(query).toBe("?page=2&size=20");
  });

  describe("IP người dùng", () => {
    const sentHeaders = async (headers: Record<string, string>) => {
      let sent = new Headers();
      server.use(
        http.get(backendUrl("/public/health"), ({ request: r }) => {
          sent = r.headers;
          return HttpResponse.json({});
        }),
      );
      await forward(request("/public/health", { headers }), segments("/public/health"));
      return sent;
    };
    beforeEach(() => vi.resetModules());
    afterEach(() => vi.unstubAllEnvs());

    it("có WEB_PROXY_SECRET thì gửi chuỗi IP kèm khóa", async () => {
      vi.stubEnv("WEB_PROXY_SECRET", " khoa-test\n");
      const { setClientIpHeaders } = await import("./client-ip");
      const headers = new Headers();
      setClientIpHeaders(
        headers,
        request("/x", { headers: { "x-forwarded-for": "34.21.192.236" } }),
      );
      expect(headers.get("x-gt-forwarded-for")).toBe("34.21.192.236");
      expect(headers.get("x-gt-proxy-secret")).toBe("khoa-test");
    });

    it("thiếu khóa vẫn gọi được backend; khóa do trình duyệt tự gửi bị bỏ", async () => {
      const sent = await sentHeaders({
        "x-forwarded-for": "34.21.192.236",
        "x-gt-forwarded-for": "1.2.3.4",
        "x-gt-proxy-secret": "gia",
      });
      expect(sent.get("x-gt-forwarded-for")).toBe("34.21.192.236");
      expect(sent.get("x-gt-proxy-secret")).toBeNull();
    });
  });

  it("chuyển tiếp body của POST cùng nguồn", async () => {
    let body: unknown;
    server.use(
      http.post(backendUrl("/admin/missions"), async ({ request: r }) => {
        body = await r.json();
        return HttpResponse.json({ id: 1 }, { status: 201 });
      }),
    );

    const res = await forward(
      request("/admin/missions", {
        method: "POST",
        headers: { origin: WEB, "content-type": "application/json" },
        body: JSON.stringify({ name: "A" }),
      }),
      segments("/admin/missions"),
    );

    expect(res.status).toBe(201);
    expect(body).toEqual({ name: "A" });
  });

  it("CSRF: POST từ trang khác (Origin khác host) bị từ chối, không gọi backend", async () => {
    const res = await forward(
      request("/admin/missions", { method: "POST", headers: { origin: "https://evil.example" } }),
      segments("/admin/missions"),
    );
    expect(res.status).toBe(403);
    expect((await res.json()).code).toBe("ERR_FORBIDDEN");
  });

  it("CSRF: POST không có Origin và không có Sec-Fetch-Site same-origin bị từ chối", async () => {
    const res = await forward(
      request("/admin/missions", { method: "POST" }),
      segments("/admin/missions"),
    );
    expect(res.status).toBe(403);
  });

  it("chặn đường dẫn ngoài admin / public và đoạn `..`", async () => {
    for (const segs of [["app", "me"], ["admin", "..", "app"], ["admin", "a/b"], []]) {
      const res = await forward(request("/x"), segs);
      expect(res.status).toBe(404);
    }
  });

  it("backend trả 401 thì xóa cookie phiên", async () => {
    server.use(
      http.get(backendUrl("/admin/me"), () =>
        HttpResponse.json({ code: "ERR_UNAUTHORIZED" }, { status: 401 }),
      ),
    );
    const res = await forward(
      request("/admin/me", { headers: { cookie: `${ADMIN_TOKEN_COOKIE}=expired` } }),
      segments("/admin/me"),
    );
    expect(res.status).toBe(401);
    expect(res.headers.get("set-cookie")).toMatch(new RegExp(`${ADMIN_TOKEN_COOKIE}=;`));
  });

  it("không kết nối được backend thì trả 502", async () => {
    server.use(http.get(backendUrl("/public/health"), () => HttpResponse.error()));
    const res = await forward(request("/public/health"), segments("/public/health"));
    expect(res.status).toBe(502);
  });
});

describe("BFF forward: backend không trả lời", () => {
  const realTimeout = AbortSignal.timeout.bind(AbortSignal);
  let waits: number[] = [];

  beforeEach(() => {
    waits = [];
    // Ghi lại thời gian chờ thật, rút ngắn để test không phải chờ
    vi.spyOn(AbortSignal, "timeout").mockImplementation((ms) => {
      waits.push(ms);
      return realTimeout(30);
    });
  });
  afterEach(() => vi.restoreAllMocks());

  const hang = async () => {
    await delay("infinite");
    return HttpResponse.json({});
  };
  /** JWT đã hết hạn: BFF đổi token trước khi gửi. */
  const expired = `h.${btoa(JSON.stringify({ exp: 1 }))}.s`;
  const session = `${ADMIN_TOKEN_COOKIE}=${expired}; ${ADMIN_REFRESH_COOKIE}=refresh-1`;

  it("GET quá 20 giây thì trả 504 dạng ProblemDetail, giữ cookie", async () => {
    server.use(http.get(backendUrl("/admin/me"), hang));
    const res = await forward(
      request("/admin/me", { headers: { cookie: `${ADMIN_TOKEN_COOKIE}=tok-1` } }),
      segments("/admin/me"),
    );
    expect(res.status).toBe(504);
    expect(res.headers.get("content-type")).toBe("application/problem+json");
    expect((await res.json()).code).toBe("ERR_INTERNAL");
    expect(res.headers.get("set-cookie")).toBeNull();
    expect(waits).toEqual([20_000]);
  });

  it.each(["POST", "PUT", "PATCH", "DELETE"])("%s chờ tới 60 giây", async (method) => {
    server.use(http.all(backendUrl("/admin/missions"), hang));
    const res = await forward(
      request("/admin/missions", { method, headers: { origin: WEB } }),
      segments("/admin/missions"),
    );
    expect(res.status).toBe(504);
    expect(waits).toEqual([60_000]);
  });

  it("đổi token không được trả lời, token cũ bị 401: trả 502, không xóa cookie phiên", async () => {
    server.use(
      http.post(backendUrl("/auth/admin/refresh"), hang),
      http.get(backendUrl("/admin/me"), () => HttpResponse.json({}, { status: 401 })),
    );
    const res = await forward(
      request("/admin/me", { headers: { cookie: session } }),
      segments("/admin/me"),
    );
    expect(res.status).toBe(502);
    expect(res.headers.get("set-cookie")).toBeNull();
  });

  it("phiên bị từ chối thật (đổi token nhận 401) thì vẫn xóa cookie", async () => {
    server.use(
      http.post(backendUrl("/auth/admin/refresh"), () => HttpResponse.json({}, { status: 401 })),
      http.get(backendUrl("/admin/me"), () => HttpResponse.json({}, { status: 401 })),
    );
    const res = await forward(
      request("/admin/me", { headers: { cookie: session } }),
      segments("/admin/me"),
    );
    expect(res.status).toBe(401);
    expect(res.headers.get("set-cookie")).toMatch(new RegExp(`${ADMIN_TOKEN_COOKIE}=;`));
  });
});
