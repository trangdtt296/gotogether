import { http, HttpResponse } from "msw";
import { server } from "@/test/msw/server";
import { waitForServer } from "./wait-for-server";

describe("waitForServer", () => {
  beforeEach(() => void vi.useFakeTimers({ toFake: ["setTimeout", "Date"] }));
  afterEach(() => void vi.useRealTimers());

  it("hỏi tới khi máy chủ chạy lại", async () => {
    let calls = 0;
    server.use(
      http.get("*/api/public/health", () =>
        ++calls < 3 ? HttpResponse.json({}, { status: 502 }) : HttpResponse.json({ status: "UP" }),
      ),
    );
    const result = waitForServer();
    await vi.advanceTimersByTimeAsync(5_000);
    await vi.waitFor(() => expect(calls).toBe(1));
    await vi.advanceTimersByTimeAsync(5_000);
    await vi.waitFor(() => expect(calls).toBe(2));
    await vi.advanceTimersByTimeAsync(5_000);
    expect(await result).toBe(true);
    expect(calls).toBe(3);
  });
});
