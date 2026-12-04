# Web admin – Next.js

Web admin (ADM-01 → ADM-26) và trang công khai `/delete-account` (ADM-24). Quy ước: [`../docs/conventions/web.md`](../docs/conventions/web.md). Giao diện làm giống mockup trong `docs/srs/ADM-xx.md`.

## Chạy dev
```bash
npm install          # lần đầu; sau đó commit package-lock.json
npm run dev          # http://localhost:3000
```
Trang `/login` hiện trạng thái backend (cần backend dev đang chạy). Khi chưa có trang đăng nhập (KAN-32), `AUTH_BYPASS=true` trong `.env.development` cho phép mở các trang quản trị như `/dashboard` bằng phiên giả; đổi `AUTH_BYPASS_ROLE` (vd `MODERATOR`) để thử menu và quyền của từng vai trò. Bản build prod luôn bỏ qua `AUTH_BYPASS`.

`npm run dev`, `build`, `typecheck` tự chạy `npm run gen:api` trước để sinh `src/lib/api/schema.d.ts` từ `contracts/openapi` (file sinh ra không commit).

## Môi trường
| File | Dùng khi |
|---|---|
| `.env.development` | `npm run dev` (commit được) |
| `.env.production` | `npm run build` – copy từ `.env.production.example`, không commit |
| `.env.local` | ghi đè trên máy cá nhân, không commit |

`NEXT_PUBLIC_APP_ENV`, `NEXT_PUBLIC_API_BASE_URL` là bắt buộc, không có giá trị mặc định: thiếu thì build / chạy báo lỗi ngay (`src/lib/env.ts`). Test (`npm test`) dùng biến của `.env.development`.

> **Windows:** mở terminal với chữ ổ đĩa viết hoa (vd `D:\...`). Chạy `npm test` từ đường dẫn `d:\...` (chữ thường, vd terminal VS Code mở theo cách khác) làm vitest nạp 2 bản module và báo `Invalid Chai property: toBeInTheDocument`.

## Lệnh
| Việc | Lệnh |
|---|---|
| Sinh kiểu API | `npm run gen:api` |
| Kiểm tra code | `npm run lint && npm run typecheck` |
| Test | `npm test` |
| Format | `npm run format` |
| Build prod | `npm run build && npm start` |

## Cấu trúc
```
src/
├── app/            (auth)/login · (admin)/… · (public)/delete-account
├── proxy.ts        chặn trang khi chưa đăng nhập (Next 16)
├── components/     ui/ (Button, Input, Badge, Card, Dialog, Toast…) · data/ (DataTable, Pagination, FilterBar) · form/ (FormRootError) · layout/ (AdminShell, Sidebar, Topbar, PageHeader) · feedback/ (NetworkBanner)
├── features/       <module backend>/api.ts · schema.ts · mocks.ts · components/
├── lib/            env · http · api/ (client, schema sinh tự động) · query/ · messages · auth/ (quyền, phiên) · navigation · list/ (useListParams) · form/ (applyApiErrorToForm) · format
├── test/           msw/ (máy chủ giả cho test)
└── styles/         tokens.css · globals.css
```
