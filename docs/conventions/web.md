# Quy ước Web (Next.js)

## Cấu trúc
```
src/
├── app/                       chỉ khai báo route + ghép component
│   ├── (auth)/login/          ADM-01
│   ├── (admin)/…              ADM-02 → ADM-26 (layout = AdminShell)
│   └── (public)/delete-account ADM-24
├── components/ui/             Button, Input, Select, Badge, Card, Dialog, ConfirmDialog, Drawer, Toast, Icon… (không gọi API)
│   └── Badge/                 mỗi component 1 thư mục: Badge.tsx, Badge.module.css, Badge.test.tsx
├── components/data/           DataTable, Pagination, KpiTile (cùng cách chia thư mục)
├── components/layout/         AdminShell, Sidebar, Topbar, PageHeader
├── features/<feature>/
│   ├── api.ts                 hook TanStack Query
│   ├── schema.ts              Zod – các kiểm tra V-xx của SRS
│   ├── components/            component của tính năng
│   └── types.ts
├── lib/                       env, http (ApiError), api/ (client + schema sinh tự động), query/ (QueryClient), auth, messages (sinh tự động), format
├── components/feedback/       NetworkBanner (banner "Mất kết nối" chung)
└── styles/tokens.css          import tokens.generated.css (sinh từ contracts/design/tokens.json, không sửa tay)
```

## Công nghệ (KAN-13 nâng cấp)

| Việc | Dùng | Không dùng |
|---|---|---|
| Framework | Next.js 16 (App Router), React 19; chặn trang bằng `src/proxy.ts` | `middleware.ts` (Next 16 đổi tên thành Proxy) |
| Gọi API | `api` (openapi-fetch) + `unwrap()` trong `lib/api/client.ts`; kiểu sinh từ OpenAPI (`npm run gen:api`) | `fetch` tay, tự khai báo interface cho response |
| Dữ liệu server | TanStack Query; lỗi chung cấu hình ở `lib/query/query-client.ts` | Tự `useEffect` + `useState` để gọi API |
| Form | react-hook-form + zod 4 (`z.url()`, `z.email()`…) | |
| Hộp thoại, menu, tab, select, tooltip | Radix UI (`radix-ui`), bọc trong `components/ui/*` với CSS Modules + `tokens.css` | Tự viết hành vi bàn phím / focus |
| Test | vitest + Testing Library; giả lập API bằng **MSW** (`src/test/msw/server.ts`) | `vi.spyOn(fetch)` |
| TypeScript | 5.9 (openapi-typescript, typescript-eslint chưa hỗ trợ 6 / 7) | |

### Mẫu một API
```ts
// features/missions/api.ts
export function useMission(id: number) {
  return useQuery({
    queryKey: ["missions", id],
    queryFn: () => unwrap(api.GET("/admin/missions/{id}", { params: { path: { id } } })),
  });
}
```

### Lỗi chung
- 401 → về `/login?next=...` (ADM-01). Mất mạng → banner "Mất kết nối" đầu trang có nút "Thử lại". Lỗi 4xx (MSG của SRS) → màn hình tự hiện theo `error.displayMessage`.
- Không tự gọi lại lỗi 4xx và mất mạng; lỗi 5xx thử lại 1 lần.
- Query / mutation tự hiện lỗi riêng thì đặt `meta: { silentError: true }`.
- Biến bỏ qua đăng nhập khi dev là `AUTH_BYPASS` (chỉ đọc ở server), không dùng tiền tố `NEXT_PUBLIC_`.

## Quy tắc
- Tên thư mục, file, route đặt bằng tiếng Anh ([naming.md](naming.md)): `(public)/delete-account`, không dùng `xoa-tai-khoan`.
- Import khác thư mục dùng alias `@/` (= `src/`), vd `import { api } from "@/lib/api/client"`; không dùng `../` (ESLint báo lỗi). File cùng thư mục và CSS module vẫn dùng `./`.
- Giao diện làm **giống mockup** trong `docs/srs/ADM-xx.md`; dùng biến CSS trong `tokens.css`.
- `page.tsx` chỉ ghép component; logic gọi API nằm trong `features/<feature>/api.ts`.
- Form: React Hook Form + Zod; mỗi rule ghi comment mã V-xx.
- Lỗi API: `ProblemDetail.code` → tra `messages.ts` để hiện đúng MSG-Axx-yy.
- Quyền: menu và nút ẩn theo vai trò (`lib/auth/permissions.ts`), backend vẫn kiểm tra lại. Bảng vai trò / quyền
  (`lib/auth/roles.generated.ts`) sinh từ `contracts/permissions/admin-roles.json` bằng `node scripts/gen-permissions.mjs`, không sửa tay.
- Màu, bo góc, đổ bóng chỉ dùng biến trong `styles/tokens.css`; cần màu mới thì thêm token, không ghi mã màu trong CSS module / TSX.
  Token, icon, logo sửa ở `contracts/design/` rồi chạy `node scripts/gen-design-tokens.mjs`; giao diện tối dùng `data-theme="dark"`.
- File ≤ 250 dòng; component ≤ ~80 dòng.
- Đầu file trang: `// ADM-04 Tạo / sửa nhiệm vụ – docs/srs/ADM-04.md`.
