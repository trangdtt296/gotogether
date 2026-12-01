import { ApiError, NetworkError } from "@/lib/http";
import { createQueryClient, shouldRetry } from "./query-client";

describe("shouldRetry", () => {
  it("không gọi lại lỗi nghiệp vụ 4xx và mất mạng", () => {
    expect(shouldRetry(0, new ApiError(400, "MSG-A04-01", undefined, undefined))).toBe(false);
    expect(shouldRetry(0, new NetworkError())).toBe(false);
  });

  it("lỗi máy chủ 5xx thử lại đúng 1 lần", () => {
    const err = new ApiError(500, undefined, undefined, undefined);
    expect(shouldRetry(0, err)).toBe(true);
    expect(shouldRetry(1, err)).toBe(false);
  });
});

describe("createQueryClient", () => {
  const setup = () => {
    const handlers = { onUnauthorized: vi.fn(), onNetworkError: vi.fn() };
    return { client: createQueryClient(handlers), handlers };
  };

  it("401 thì về trang đăng nhập", async () => {
    const { client, handlers } = setup();
    await client
      .fetchQuery({
        queryKey: ["x"],
        queryFn: () => Promise.reject(new ApiError(401, "MSG-01-04", undefined, undefined)),
      })
      .catch(() => undefined);
    expect(handlers.onUnauthorized).toHaveBeenCalledOnce();
  });

  it("mất mạng thì bật banner, trừ query đánh dấu silentError", async () => {
    const { client, handlers } = setup();
    const fail = () => Promise.reject(new NetworkError());
    await client.fetchQuery({ queryKey: ["a"], queryFn: fail }).catch(() => undefined);
    await client
      .fetchQuery({ queryKey: ["b"], queryFn: fail, meta: { silentError: true } })
      .catch(() => undefined);
    expect(handlers.onNetworkError).toHaveBeenCalledOnce();
  });
});
