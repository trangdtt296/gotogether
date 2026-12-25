import { MutationObserver, QueryObserver } from "@tanstack/react-query";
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
    const handlers = {
      onUnauthorized: vi.fn(),
      onConnectionError: vi.fn(),
      onRetryObsolete: vi.fn(),
      onErrorNotice: vi.fn(),
      waitForServer: vi.fn(() => Promise.resolve(true)),
    };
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

  it("mất mạng thì toast MSG-A01-05, trừ query đánh dấu silentError", async () => {
    const { client, handlers } = setup();
    const fail = () => Promise.reject(new NetworkError());
    await client.fetchQuery({ queryKey: ["a"], queryFn: fail }).catch(() => undefined);
    await client
      .fetchQuery({ queryKey: ["b"], queryFn: fail, meta: { silentError: true } })
      .catch(() => undefined);
    expect(handlers.onConnectionError).toHaveBeenCalledOnce();
    expect(handlers.onConnectionError.mock.calls[0]?.[0]).toMatchObject({ title: "Mất kết nối" });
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

  const busy = {
    title: "Hệ thống đang bận",
    description: "Máy chủ chưa phản hồi. Bạn thử lại sau ít phút.",
  };
  const serverError = new ApiError(500, undefined, undefined, undefined);

  it("5xx khi tải dữ liệu thì toast MSG-A01-06", async () => {
    const { client, handlers } = setup();
    await client
      .fetchQuery({ queryKey: ["d"], queryFn: () => Promise.reject(serverError), retry: false })
      .catch(() => undefined);
    expect(handlers.onConnectionError).toHaveBeenCalledWith(busy, expect.any(Function));
  });

  it("5xx khi gửi thì toast MSG-A01-06, Thử lại gửi lại đúng dữ liệu vừa gửi", async () => {
    const { client, handlers } = setup();
    const send = vi
      .fn((reason: string) => Promise.resolve(reason))
      .mockRejectedValueOnce(serverError);
    const onSuccess = vi.fn();
    const observer = new MutationObserver(client, {
      mutationFn: (v: string) => send(v),
      onSuccess,
    });
    observer.subscribe(() => undefined);
    await observer.mutate("lý do A").catch(() => undefined);
    expect(handlers.onConnectionError).toHaveBeenCalledWith(busy, expect.any(Function));

    handlers.onConnectionError.mock.calls[0]?.[1]();
    await vi.waitFor(() => expect(onSuccess).toHaveBeenCalledOnce());
    expect(send.mock.calls.map((c) => c[0])).toEqual(["lý do A", "lý do A"]);
  });

  it("đóng form hoặc gửi lại từ form thì ẩn toast Thử lại cũ", async () => {
    const { client, handlers } = setup();
    const observer = new MutationObserver(client, {
      mutationFn: () => Promise.reject(serverError),
    });
    const close = observer.subscribe(() => undefined);
    await observer.mutate().catch(() => undefined);
    expect(handlers.onRetryObsolete).not.toHaveBeenCalled();
    await observer.mutate().catch(() => undefined);
    expect(handlers.onRetryObsolete).toHaveBeenCalledOnce();
    close();
    expect(handlers.onRetryObsolete).toHaveBeenCalledTimes(2);
  });

  it("502 khi tải thì tự tải lại khi máy chủ chạy; 500 thì không tự tải", async () => {
    const { client, handlers } = setup();
    const load = vi.fn(() => Promise.resolve("ok"));
    load.mockRejectedValueOnce(new ApiError(502, undefined, undefined, undefined));
    const options = { queryKey: ["f"], queryFn: load, retry: false };
    const close = new QueryObserver(client, options).subscribe(() => undefined);
    await vi.waitFor(() => expect(client.getQueryData(["f"])).toBe("ok"));
    expect(handlers.onConnectionError).toHaveBeenCalledOnce();
    expect(handlers.onRetryObsolete).toHaveBeenCalledOnce();
    close();

    const failed = { queryKey: ["g"], queryFn: () => Promise.reject(serverError), retry: false };
    await client.fetchQuery(failed).catch(() => undefined);
    expect(handlers.waitForServer).toHaveBeenCalledOnce();
  });

  it("connectionErrorOnly: chỉ toast khi mất mạng / 5xx, không về trang đăng nhập khi 401", async () => {
    const { client, handlers } = setup();
    const run = (err: Error) =>
      client
        .getMutationCache()
        .build(client, {
          mutationFn: () => Promise.reject(err),
          meta: { connectionErrorOnly: true },
        })
        .execute(undefined)
        .catch(() => undefined);
    await run(new ApiError(401, undefined, undefined, undefined));
    await run(new ApiError(403, undefined, undefined, undefined));
    expect(handlers.onUnauthorized).not.toHaveBeenCalled();
    expect(handlers.onErrorNotice).not.toHaveBeenCalled();
    await run(new NetworkError());
    expect(handlers.onConnectionError).toHaveBeenCalledOnce();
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
