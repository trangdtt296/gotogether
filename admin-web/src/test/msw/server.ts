import { setupServer } from "msw/node";
import { env } from "@/lib/env";

/** Máy chủ giả cho test: mỗi test tự khai báo handler bằng `server.use(...)`. */
export const server = setupServer();

/** Ghép đường dẫn API với base URL đang cấu hình, vd `apiUrl("/public/health")`. */
export const apiUrl = (path: string) => `${env.apiBaseUrl}${path}`;
