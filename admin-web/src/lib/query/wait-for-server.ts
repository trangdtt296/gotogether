import { api } from "@/lib/api/client";

const INTERVAL_MS = 5_000;
/** Bản dev trên Render ngủ khi không ai dùng, thức dậy mất khoảng 90 giây. */
const LIMIT_MS = 180_000;

const isUp = () =>
  api.GET("/public/health").then(
    ({ response }) => response.ok,
    () => false,
  );

/** Hỏi máy chủ mỗi 5 giây tới khi chạy lại (`true`), quá 3 phút thì thôi (`false`). */
export async function waitForServer(): Promise<boolean> {
  const deadline = Date.now() + LIMIT_MS;
  while (Date.now() < deadline) {
    await new Promise((resolve) => setTimeout(resolve, INTERVAL_MS));
    if (await isUp()) return true;
  }
  return false;
}
