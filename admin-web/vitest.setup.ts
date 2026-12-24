import "@testing-library/jest-dom/vitest";
import { server } from "@/test/msw/server";

// Yêu cầu nào chưa có handler thì báo lỗi, tránh test gọi mạng thật
// (MSW 3 đổi tên onUnhandledRequest thành onUnhandledFrame)
beforeAll(() => server.listen({ onUnhandledFrame: "error" }));
afterEach(() => server.resetHandlers());
afterAll(() => server.close());

// jsdom không có scrollIntoView; Radix Select gọi khi mở danh sách
if (typeof Element !== "undefined") Element.prototype.scrollIntoView ??= () => {};

// jsdom không có ResizeObserver; Radix Checkbox trong form gọi khi hiện
globalThis.ResizeObserver ??= class {
  observe() {}
  unobserve() {}
  disconnect() {}
};
