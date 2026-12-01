# Web admin – Next.js

Web admin (ADM-01 → ADM-26) và trang công khai `/delete-account` (ADM-24). Quy ước: [`../docs/conventions/web.md`](../docs/conventions/web.md). Giao diện làm giống mockup trong `docs/srs/ADM-xx.md`.

## Chạy dev
```bash
npm install          # lần đầu; sau đó commit package-lock.json
npm run dev          # http://localhost:3000
```
Trang `/login` hiện trạng thái backend (cần backend dev đang chạy). Khi chưa có API đăng nhập, `NEXT_PUBLIC_AUTH_BYPASS=true` trong `.env.development` cho phép mở các trang quản trị như `/dashboard`.

## Môi trường
| File | Dùng khi |
|---|---|
| `.env.development` | `npm run dev` (commit được) |
| `.env.production` | `npm run build` – copy từ `.env.production.example`, không commit |
| `.env.local` | ghi đè trên máy cá nhân, không commit |

## Lệnh
| Việc | Lệnh |
|---|---|
| Kiểm tra code | `npm run lint && npm run typecheck` |
| Test | `npm test` |
| Format | `npm run format` |
| Build prod | `npm run build && npm start` |

## Cấu trúc
```
src/
├── app/            (auth)/login · (admin)/… · (public)/delete-account
├── components/     ui/ (Button, Input, StatusPill, Card) · layout/ (AdminShell, Sidebar, Topbar, PageHeader)
├── features/       <tính năng>/api.ts · schema.ts · components/
├── lib/            env · http · messages (sinh tự động) · auth · format
└── styles/         tokens.css · globals.css
```
