import { http, HttpResponse } from "msw/http";
import { ApiError, errorMessageOf, NetworkError } from "@/lib/http";
import { apiUrl, server } from "@/test/msw/server";
import { api, unwrap } from "./client";

describe("api + unwrap", () => {
  it("trả data khi thành công", async () => {
    server.use(
      http.get(apiUrl("/public/health"), () =>
        HttpResponse.json({
          status: "UP",
          env: "dev",
          version: "0.1.0",
          serverTime: "2026-12-01T01:00:00Z",
          gameTimeZone: "Asia/Ho_Chi_Minh",
        }),
      ),
    );
    const data = await unwrap(api.GET("/public/health"));
    expect(data.status).toBe("UP");
  });

  it("chuyển ProblemDetail thành ApiError có mã MSG", async () => {
    server.use(
      http.get(apiUrl("/public/app-config"), () =>
        HttpResponse.json({ code: "MSG-A04-01", detail: "Lỗi" }, { status: 400 }),
      ),
    );
    const err = await unwrap(
      api.GET("/public/app-config", { params: { query: { platform: "IOS" } } }),
    ).catch((e: unknown) => e);
    expect(err).toBeInstanceOf(ApiError);
    expect((err as ApiError).code).toBe("MSG-A04-01");
    expect((err as ApiError).status).toBe(400);
  });

  it("QĐ-47: đọc params để điền vào nội dung MSG", async () => {
    server.use(
      http.get(apiUrl("/public/app-config"), () =>
        HttpResponse.json({ code: "MSG-03-10", params: { "số phút": 15 } }, { status: 429 }),
      ),
    );
    const err = (await unwrap(
      api.GET("/public/app-config", { params: { query: { platform: "IOS" } } }),
    ).catch((e: unknown) => e)) as ApiError;
    expect(err.params).toEqual({ "số phút": 15 });
  });

  it("mất kết nối thì ném NetworkError", async () => {
    server.use(http.get(apiUrl("/public/health"), () => HttpResponse.error()));
    await expect(unwrap(api.GET("/public/health"))).rejects.toBeInstanceOf(NetworkError);
  });
});

describe("errorMessageOf", () => {
  it("không bao giờ hiện chữ kỹ thuật", () => {
    expect(errorMessageOf(new NetworkError())).toBe(
      "Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại.",
    );
    expect(errorMessageOf(new ApiError(500, undefined, undefined, undefined))).toBe(
      "Máy chủ chưa phản hồi. Bạn thử lại sau ít phút.",
    );
    expect(errorMessageOf(new Error("boom"))).toBe(
      "Máy chủ chưa phản hồi. Bạn thử lại sau ít phút.",
    );
  });

  it("có mã MSG thì hiện MSG, 4xx không mã thì hiện detail backend", () => {
    expect(errorMessageOf(new ApiError(503, "MSG-A01-06", undefined, undefined))).toBe(
      "Máy chủ chưa phản hồi. Bạn thử lại sau ít phút.",
    );
    expect(
      errorMessageOf(new ApiError(404, undefined, "Không tìm thấy đường dẫn.", undefined)),
    ).toBe("Không tìm thấy đường dẫn.");
  });
});
