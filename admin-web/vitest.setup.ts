import "@testing-library/jest-dom/vitest";
import { server } from "@/test/msw/server";

// Yêu cầu nào chưa có handler thì báo lỗi, tránh test gọi mạng thật
beforeAll(() => server.listen({ onUnhandledRequest: "error" }));
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
