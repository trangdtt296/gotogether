import { ApiError, apiFetch, NetworkError } from "./http";

describe("apiFetch", () => {
  afterEach(() => vi.restoreAllMocks());

  it("trả JSON khi thành công", async () => {
    vi.spyOn(globalThis, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ status: "UP" }), { status: 200 }),
    );
    await expect(apiFetch<{ status: string }>("/public/health")).resolves.toEqual({ status: "UP" });
  });

  it("chuyển ProblemDetail thành ApiError có mã MSG", async () => {
    vi.spyOn(globalThis, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ code: "MSG-A04-01", detail: "Lỗi" }), { status: 400 }),
    );
    const err = await apiFetch("/admin/missions").catch((e: unknown) => e);
    expect(err).toBeInstanceOf(ApiError);
    expect((err as ApiError).code).toBe("MSG-A04-01");
    expect((err as ApiError).status).toBe(400);
  });

  it("QĐ-47: đọc params và điền vào nội dung MSG", async () => {
    vi.spyOn(globalThis, "fetch").mockResolvedValue(
      new Response(JSON.stringify({ code: "MSG-03-10", params: { "số phút": 15 } }), {
        status: 429,
      }),
    );
    const err = (await apiFetch("/auth/login").catch((e: unknown) => e)) as ApiError;
    expect(err.params).toEqual({ "số phút": 15 });
    expect(err.displayMessage).toContain("15 phút");
    expect(err.displayMessage).not.toContain("{số phút}");
  });

  it("lỗi mạng thành NetworkError", async () => {
    vi.spyOn(globalThis, "fetch").mockRejectedValue(new TypeError("Failed to fetch"));
    await expect(apiFetch("/public/health")).rejects.toBeInstanceOf(NetworkError);
  });
});
