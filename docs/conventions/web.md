# Quy ước Web (Next.js)

## Cấu trúc
```
src/
├── app/                       chỉ khai báo route + ghép component
│   ├── (auth)/login/          ADM-01
│   ├── (admin)/…              ADM-02 → ADM-26 (layout = AdminShell)
│   └── (public)/delete-account ADM-24
├── components/ui/             Button, Input, StatusPill, Card… (không gọi API)
├── components/layout/         AdminShell, Sidebar, Topbar, PageHeader
├── features/<feature>/
│   ├── api.ts                 hook TanStack Query
│   ├── schema.ts              Zod – các kiểm tra V-xx của SRS
│   ├── components/            component của tính năng
│   └── types.ts
├── lib/                       env, http, auth, messages (sinh tự động), format
└── styles/tokens.css          token màu, font, bo góc GT
```

## Quy tắc
- Tên thư mục, file, route đặt bằng tiếng Anh ([naming.md](naming.md)): `(public)/delete-account`, không dùng `xoa-tai-khoan`.
- Giao diện làm **giống mockup** trong `docs/srs/ADM-xx.md`; dùng biến CSS trong `tokens.css`.
- `page.tsx` chỉ ghép component; logic gọi API nằm trong `features/<feature>/api.ts`.
- Form: React Hook Form + Zod; mỗi rule ghi comment mã V-xx.
- Lỗi API: `ProblemDetail.code` → tra `messages.ts` để hiện đúng MSG-Axx-yy.
- Quyền: menu và nút ẩn theo vai trò (`lib/auth/permissions.ts`), backend vẫn kiểm tra lại.
- File ≤ 250 dòng; component ≤ ~80 dòng.
- Đầu file trang: `// ADM-04 Tạo / sửa nhiệm vụ – docs/srs/ADM-04.md`.
