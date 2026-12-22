import { setupServer } from "msw/node";
import { API_PROXY_PATH } from "@/lib/env";
import { serverEnv } from "@/lib/server-env";

/** Máy chủ giả cho test: mỗi test tự khai báo handler bằng `server.use(...)`. */
export const server = setupServer();

/** Địa chỉ BFF mà client trên trình duyệt gọi, vd `apiUrl("/public/health")`. */
export const apiUrl = (path: string) => `${window.location.origin}${API_PROXY_PATH}${path}`;

/** Địa chỉ backend thật mà BFF chuyển tiếp tới, vd `backendUrl("/admin/users")`. */
export const backendUrl = (path: string) => `${serverEnv().apiBaseUrl}${path}`;
