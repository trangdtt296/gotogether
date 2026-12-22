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
    const handlers = { onUnauthorized: vi.fn(), onNetworkError: vi.fn(), onErrorNotice: vi.fn() };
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

  it("403 thì toast nội dung backend trả", async () => {
    const { client, handlers } = setup();
    const err = new ApiError(
      403,
      undefined,
      "Bạn không có quyền thực hiện thao tác này.",
      undefined,
    );
    await client
      .fetchQuery({ queryKey: ["c"], queryFn: () => Promise.reject(err) })
      .catch(() => undefined);
    expect(handlers.onErrorNotice).toHaveBeenCalledWith({
      title: "Bạn không có quyền thực hiện thao tác này.",
    });
  });

  it("5xx của mutation thì toast MSG-A01-06; 5xx của query để màn hình tự hiện", async () => {
    const { client, handlers } = setup();
    const err = new ApiError(500, undefined, undefined, undefined);
    await client
      .fetchQuery({ queryKey: ["d"], queryFn: () => Promise.reject(err), retry: false })
      .catch(() => undefined);
    expect(handlers.onErrorNotice).not.toHaveBeenCalled();

    await client
      .getMutationCache()
      .build(client, { mutationFn: () => Promise.reject(err) })
      .execute(undefined)
      .catch(() => undefined);
    expect(handlers.onErrorNotice).toHaveBeenCalledWith({
      title: "Hệ thống đang bận",
      description: "Máy chủ chưa phản hồi. Bạn thử lại sau ít phút.",
    });
  });

  it("lỗi nghiệp vụ 4xx không xử lý chung", async () => {
    const { client, handlers } = setup();
    const err = new ApiError(409, "MSG-A04-01", undefined, undefined);
    await client
      .fetchQuery({ queryKey: ["e"], queryFn: () => Promise.reject(err) })
      .catch(() => undefined);
    expect(handlers.onErrorNotice).not.toHaveBeenCalled();
    expect(handlers.onUnauthorized).not.toHaveBeenCalled();
  });
});
