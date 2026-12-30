import { z } from "zod";

// Next.js chạy file này trước mọi code khác ở trình duyệt. Mặc định zod gọi thử `new Function`, bị CSP
// (src/lib/security-headers.ts) chặn và ghi thành vi phạm ở mọi trang, nên tắt trước khi có schema nào
z.config({ jitless: true });
