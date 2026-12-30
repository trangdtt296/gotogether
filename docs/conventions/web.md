# Quy ước Web (Next.js)

## Cấu trúc
```
src/
├── app/                       chỉ khai báo route + ghép component
│   ├── page.tsx               "/" → màn mặc định theo vai trò (ADM-01 BR-06) hoặc /login
│   ├── (auth)/login/          ADM-01
│   ├── (admin)/…              ADM-02 → ADM-26 (layout: requireSession + SessionProvider + AdminShell)
│   └── (public)/delete-account ADM-24
├── proxy.ts                   chặn trang khi chưa có cookie phiên (Next 16)
├── components/ui/             Button, Input, Select, Badge, Card, Dialog, ConfirmDialog, Drawer, Toast, Icon… (không gọi API)
│   └── Badge/                 mỗi component 1 thư mục: Badge.tsx, Badge.module.css, Badge.test.tsx
├── components/data/           DataTable, Pagination, FilterPanel, FilterGrid, KpiTile, StatCard; texts.ts (chữ dùng chung của bảng)
├── components/form/           FormRootError (lỗi chung của form)
├── components/layout/         AdminShell, Sidebar, PageHeader
├── components/feedback/       connectionToast (toast "Mất kết nối", "Hệ thống đang bận" chung)
├── features/<feature>/        tên trùng module backend: missions, groups, proposals, moderation, users…
│   ├── api.ts                 query key factory + hook TanStack Query (chỉ ở đây gọi `api`)
│   ├── schema.ts              Zod – các kiểm tra V-xx của SRS
│   ├── mocks.ts               handler MSW + dữ liệu mẫu dùng chung cho test của feature (khi cần)
│   └── components/            XxxTable, XxxForm, XxxFilters…
├── lib/
│   ├── env.ts                 biến môi trường (bắt buộc, không có giá trị mặc định)
│   ├── http.ts                ApiError (code MSG, params, fieldErrors), NetworkError, errorMessageOf
│   ├── api/                   client openapi-fetch + unwrap(); schema.d.ts sinh tự động
│   ├── query/                 QueryClient + xử lý lỗi chung
│   ├── messages.ts            getMsg / requireMsg / msgButtons / COMMON_MSG (danh mục sinh tự động)
│   ├── auth/                  permissions (quyền), session (đọc phiên ở server, requireScreen),
│   │                          session-context (useSession, useCan), session-config (cookie, AUTH_BYPASS)
│   ├── navigation.ts          menu trái + màn mặc định theo vai trò
│   ├── list/                  useListParams (trạng thái màn danh sách trên URL)
│   ├── form/                  applyApiErrorToForm (lỗi API → form)
│   └── format.ts              ngày giờ, số theo vi-VN
└── styles/tokens.css          import tokens.generated.css (sinh từ contracts/design/tokens.json, không sửa tay)
```

## Công nghệ (KAN-13 nâng cấp)

| Việc | Dùng | Không dùng |
|---|---|---|
| Framework | Next.js 16 (App Router), React 19; chặn trang bằng `src/proxy.ts` | `middleware.ts` (Next 16 đổi tên thành Proxy) |
| Gọi API | `api` (openapi-fetch) + `unwrap()` trong `lib/api/client.ts`; kiểu sinh từ OpenAPI (`npm run gen:api`) | `fetch` tay, tự khai báo interface cho response |
| Dữ liệu server | TanStack Query; lỗi chung cấu hình ở `lib/query/query-client.ts` | Tự `useEffect` + `useState` để gọi API |
| Trạng thái danh sách, bộ lọc, tab | Trên URL: `useListParams` (phân trang ở API), `useClientTable` (danh mục nhỏ), `useUrlState` / `useUrlPaging` (tab, bộ lọc riêng của màn) | `useState` cho bộ lọc / trang |
| Form | react-hook-form + zod 4 (`z.url()`, `z.email()`…) + `applyApiErrorToForm` | |
| Hộp thoại, menu, tab, select, tooltip | Radix UI (`radix-ui`), bọc trong `components/ui/*` với CSS Modules + `tokens.css` | Tự viết hành vi bàn phím / focus |
| Test | vitest + Testing Library; giả lập API bằng **MSW** (`src/test/msw/server.ts`) | `vi.spyOn(fetch)` |
| TypeScript | 5.9 (openapi-typescript, typescript-eslint chưa hỗ trợ 6 / 7) | |

## Khuôn một tính năng

### API
```ts
// features/missions/api.ts
export const missionKeys = {
  all: ["missions"] as const,
  list: (p: ListParams<MissionFilter>) => [...missionKeys.all, "list", p] as const,
  detail: (id: number) => [...missionKeys.all, id] as const,
};

export function useMission(id: number) {
  return useQuery({
    queryKey: missionKeys.detail(id),
    queryFn: () => unwrap(api.GET("/admin/missions/{id}", { params: { path: { id } } })),
  });
}
// Mutation xong: queryClient.invalidateQueries({ queryKey: missionKeys.all })
```
- Kiểu dữ liệu chỉ dùng `Schema<"Xxx">` sinh từ OpenAPI. Kiểu riêng của giao diện đặt cạnh component dùng nó.
- `ListParams.page` bắt đầu từ 1, giống API (`PageResponse.page` cũng từ 1). Gửi lên API bằng `toPageQuery(list.params)` → `{ page, size, sort }`.

### Màn danh sách
```tsx
const FILTERS = ["status", "q"] as const;
const list = useListParams(FILTERS, { defaultSort: "createdAt,desc" });
const query = useMissions(list.params);

<FilterPanel
  search={{ key: "q", label: "Tìm kiếm", placeholder: "Tên nhiệm vụ" }}
  fields={[{ key: "status", label: "Trạng thái", options: STATUS_OPTIONS }]}
  values={list.params.filters} onApply={list.setFilters}
/>
<DataTable
  rows={query.data?.items} loading={query.isLoading}
  error={query.isError ? { message: errorMessageOf(query.error), onRetry: query.refetch } : undefined}
  activeFilters={list.activeFilterLabels(FILTER_LABELS)} onClearFilters={list.clearFilters}
  noResultMessage={requireMsg("MSG-A16-03").body} …
/>
<Pagination page={list.params.page} pageSize={list.params.pageSize} total={query.data?.totalItems ?? 0}
  onPageChange={list.setPage} onPageSizeChange={list.setPageSize} />
```
- Màn có bảng dùng `FilterPanel` + `DataTable` + `Pagination`; nút chính (Thêm, Xuất CSV) đặt ở `PageHeader.actions`. `FilterPanel`: ô tìm và mọi bộ lọc luôn hiện, không thu gọn; nút "Tìm kiếm" (có icon và chữ) ở góc phải, không tự dựng ô tìm riêng; ô lọc rộng 224px, ô tìm gấp đôi (màn ít ô co được tới 400px để vừa một hàng; chỉ tìm tên ngắn thì đặt `search.short` cho bằng ô lọc, vd Danh mục thành phố), xếp nối tiếp và hết chỗ thì xuống hàng (máy tính bảng 2 cột, điện thoại 1 cột); nút "Tìm kiếm" luôn sát mép phải khung; màn không có nút "Tìm kiếm" (Dashboard, Lịch, Bảng xếp hạng…) dùng `FilterGrid` + `FilterItem` để có cùng lưới, không đặt bề rộng riêng (phần không phải ô lọc, vd tiến độ xếp lịch, đặt trong `FilterWide` để lấp hết chỗ còn lại bên phải); khoảng ngày dùng một ô `type: "dateRange"` (`key` = ngày đầu, `toKey` = ngày cuối, lịch đôi `DateRangePicker`), không đặt hai ô ngày riêng; chỉ lọc khi bấm "Tìm kiếm" hoặc Enter. Danh mục nhỏ, API trả đủ một lần: dùng `useClientTable`.
- Tóm tắt trạng thái / số liệu đầu màn dùng `StatCardGroup` + `StatCard` (ô icon màu, nhãn, giá trị lớn).
- Danh sách lớn: bộ lọc, sắp xếp, phân trang làm ở API. Trạng thái nằm trên URL nên F5, chia sẻ link, đăng nhập lại, bấm Back đều giữ nguyên. Áp dụng cho mọi màn có bộ lọc, tab hoặc phân trang, kể cả danh mục nhỏ lọc trên trình duyệt; nội dung chưa lưu thì không đưa lên URL. Test dùng `src/test/search-params.ts` để giả thanh địa chỉ.
- Đổi bộ lọc, sắp xếp hoặc cỡ trang thì tự về trang 1.
- Đổi `?…` mà vẫn ở cùng trang thì dùng `replaceQuery` / `pushQuery` (`lib/list/use-url-state`), không dùng `router.replace` / `router.push`: router gọi máy chủ web một lượt rồi mới đổi URL, API phải chờ thêm.
- Bảng dùng `placeholderData: keepPreviousData` phải truyền `refreshing={query.isPlaceholderData}`: giữ dòng cũ (mờ đi) và hiện vạch đang tải ở đầu bảng.

### Form
```tsx
const { register, handleSubmit, setError, formState } = useForm<Values>({ resolver: zodResolver(schema) });
const save = useSaveMission();
const onSubmit = handleSubmit((values) =>
  save.mutate(values, {
    onError: (error) => applyApiErrorToForm(error, setError, { fields: FIELDS, codeToField: { "MSG-A04-02": "title" } }),
  }),
);

<Input label="Tên" {...register("title")} error={formState.errors.title?.message} />
<FormRootError errors={formState.errors} />
<Button type="submit" loading={save.isPending}>Lưu</Button>
```
- Mỗi rule zod ghi comment mã V-xx.
- Lỗi theo ô của backend (`errors[].field`) và mã MSG khai báo trong `codeToField` hiện dưới đúng ô. Lỗi còn lại hiện ở `FormRootError`.
- Hành động phá hủy / nhạy cảm dùng `ConfirmDialog`.

### Trang
```tsx
// ADM-16 Người dùng – docs/srs/ADM-16.md
export default async function UsersPage() {
  await requireScreen("ADM-16");
  return (<><PageHeader title="Người dùng" /><UsersTable /></>);
}
```
- `page.tsx` khoảng 40 dòng: gọi `requireScreen`, rồi ghép component của feature.

## Lỗi chung
| Lỗi | Xử lý | Màn hình làm gì |
|---|---|---|
| 401 | Về `/login?next=...` (ADM-01) | Không |
| Mất mạng, 5xx (tải và gửi) | Toast "Mất kết nối" (MSG-A01-05), "Hệ thống đang bận" (MSG-A01-06) hoặc MSG riêng nếu có mã, có nút "Thử lại". 502 / 503 / 504 khi tải thì tự tải lại khi máy chủ chạy | Chưa có dữ liệu nào: `<LoadError>` (`DataTable` đã có sẵn). Không vẽ `Banner` |
| 403 | Toast nội dung backend trả ("Bạn không có quyền…") | Không |
| 4xx khác (MSG của SRS) | Không xử lý chung | Form: `applyApiErrorToForm`; còn lại: `if (isBusinessError(error)) toast(...)` |

- Không tự gọi lại lỗi 4xx và mất mạng; lỗi 5xx thử lại 1 lần.
- Query / mutation tự hiện mọi lỗi của nó thì đặt `meta: { silentError: true }`.
- Không hiện `error.message` cho người dùng (có thể là chữ kỹ thuật kiểu "HTTP 500"); dùng `errorMessageOf`.
- Toast: gọi `toast({ title, tone })` ở bất kỳ đâu (không cần hook). `useToast()` vẫn dùng được.

## Phiên và quyền
- `(admin)/layout.tsx` gọi `requireSession()`: chưa có phiên thì về `/login`. Phiên được đưa xuống qua `SessionProvider`.
- Mỗi trang gọi `await requireScreen("ADM-xx")`. Vai trò không được xem màn thì chuyển về màn mặc định của vai trò (ADM-01 BR-06, `DEFAULT_SCREEN_HREF`).
- Nút nhạy cảm: `const canLock = useCan("ADM-16:LOCK")`. Kiểm tra theo **mã quyền**, không theo tên vai trò.
- Menu trái lọc theo vai trò (`menuForRole`). Giao diện chỉ ẩn để trải nghiệm tốt hơn, backend luôn kiểm tra lại quyền.
- Bảng vai trò / quyền (`lib/auth/roles.generated.ts`) sinh từ `contracts/permissions/admin-roles.json` bằng `node scripts/gen-permissions.mjs`, không sửa tay.
- **BFF:** trình duyệt gọi `/api/...` của web admin (`app/api/[...path]/route.ts` → `lib/bff/forward.ts`); server Next gắn token từ cookie httpOnly `gt_admin_token` rồi chuyển tiếp tới backend. Chỉ chuyển `/admin/...`, `/public/...`; method ghi dữ liệu phải cùng nguồn (`Origin`, chống CSRF); backend trả 401 thì xóa cookie. Client `api` (openapi-fetch) chỉ dùng ở Client Component.
- KAN-32 (ADM-01) làm phần đăng nhập (đặt cookie httpOnly, `SameSite=Lax`, `Secure` ở prod) và đọc phiên thật trong `getAdminSession()`. Các chỗ khác không phải đổi.

## Môi trường
- `NEXT_PUBLIC_MAP_TILE_URL`, `NEXT_PUBLIC_MAP_ATTRIBUTION` (trình duyệt): nền bản đồ Leaflet của ADM-18, bắt buộc như `NEXT_PUBLIC_APP_ENV`.
- `NEXT_PUBLIC_APP_ENV` (trình duyệt) và `API_BASE_URL` (chỉ server, địa chỉ backend cho BFF) bắt buộc, không có giá trị mặc định. Máy dev lấy từ `.env.development`, test dùng cùng file, CI đặt khi build.
- `AUTH_BYPASS=true` (chỉ đọc ở server, không dùng tiền tố `NEXT_PUBLIC_`): bỏ qua đăng nhập khi dev bằng phiên giả. Vai trò của phiên giả lấy từ `AUTH_BYPASS_ROLE`. Bản build prod luôn bỏ qua biến này.

## Quy tắc
- Tên thư mục, file, route đặt bằng tiếng Anh ([naming.md](naming.md)): `(public)/delete-account`, không dùng `xoa-tai-khoan`.
- Import khác thư mục dùng alias `@/` (= `src/`), vd `import { api } from "@/lib/api/client"`; không dùng `../` (ESLint báo lỗi). File cùng thư mục và CSS module vẫn dùng `./`.
- Component dùng chung import qua `index.ts` của nhóm: `@/components/ui`, `@/components/data`, `@/components/form`, `@/components/layout`, `@/components/feedback`. Bên trong cùng một nhóm thì import file trực tiếp (vd `@/components/ui/Button/Button`) để tránh import vòng.
- Tên file: component React PascalCase (`Badge/Badge.tsx`), còn lại kebab-case, hook bắt đầu bằng `use-` (xem [naming.md](naming.md)).
- Một feature gồm mọi màn của cùng module backend: ADM-03, ADM-04, ADM-05 đều ở `features/missions/`.
- Giao diện làm **giống mockup** trong `docs/srs/ADM-xx.md`; chỉ dùng component trong `components/` và biến trong `tokens.css`. Cần component dùng chung mới thì thêm vào `components/`, không viết riêng trong feature rồi copy sang màn khác.
- Chữ hiển thị lấy từ MSG:
  - Mã ghi sẵn trong code dùng `requireMsg` (thiếu mã thì báo lỗi ngay).
  - Mã do backend trả dùng `getMsg` / `errorMessageOf`.
  - Không ghi chữ dự phòng kiểu `?? "Mất kết nối"`.
- Màu, bo góc, đổ bóng chỉ dùng biến trong `styles/tokens.css`; cần màu mới thì thêm token, không ghi mã màu trong CSS module / TSX.
  Token, icon, logo, hình tem (`stamps/`) sửa ở `contracts/design/` rồi chạy `node scripts/gen-design-tokens.mjs`; giao diện tối dùng `data-theme="dark"`.
  Bộ giao diện người dùng chọn: thêm vào `contracts/design/themes.json` (script sinh tự kiểm tra tương phản), gắn bằng `data-design` trên `<html>` (`lib/design/`). Màu mang nghĩa trạng thái / độ khó không lấy từ `--action*`.
  Web admin có theme riêng (cam `#F6671E`, font Manrope, nền trắng) ghi đè ở `contracts/design/admin-theme.json`; trang công khai đặt `data-brand="app"` trên `<main>` để giữ màu của app.
- File ≤ 250 dòng; component ≤ ~80 dòng.
- Đầu file trang ghi `// ADM-04 Tạo / sửa nhiệm vụ – docs/srs/ADM-04.md`. Chỗ xử lý ghi `// ADM-xx BR-yy`. Tên test bắt đầu bằng mã AT.
- Trước khi code một màn, đọc `docs/ba-notes.md`: quyết định đã chốt ở đó được ưu tiên hơn SRS.

## Responsive

- Mọi màn phải co giãn: nội dung dùng hết chiều rộng màn hình, không đặt `max-width` cho cả trang; trang không được cuộn ngang (chỉ bảng cuộn ngang bên trong khi hẹp).
- Bố cục nhiều cột và khung lọc đổi theo `@container` (bề rộng vùng chứa), không theo bề rộng màn hình.
- Cửa sổ ≤ 1100 px thì menu trái tự thu gọn.
- Kiểm tra ở 1920, 1440, 1280 và 900 px.

## Thay đổi chưa lưu

Màn có nhập liệu phải hỏi trước khi bỏ thay đổi, dùng popup chung "Bỏ thay đổi?" (nội dung MSG-A26-12, cùng chữ với MSG-41-02), không tự viết popup riêng. Code ở `components/feedback/UnsavedChanges`.

- **Trang** (soạn điều khoản, tham số hệ thống, các màn soạn như ADM-04): đặt `<UnsavedChangesGuard dirty={...} />`. Khi `dirty`, bấm đường dẫn đầu trang hoặc menu trái sẽ hỏi; đóng tab, tải lại thì trình duyệt hỏi. Nút Back của trình duyệt chưa được chặn.
- **Ngăn kéo / hộp thoại có form**: dùng `useConfirmClose(dirty, onClose)`; chỗ nào người dùng đóng (Esc, ×, nền mờ, nút Hủy) gọi `requestClose`, và đặt `dialog` trong JSX. Đóng sau khi lưu thành công thì gọi thẳng `onClose`.
- `dirty` lấy từ `formState.isDirty` (react-hook-form) hoặc so với giá trị đã lưu; chưa sửa gì thì không hỏi.
- Trang soạn không có nút Back riêng: quay lại bằng đường dẫn đầu trang (xem `breadcrumbsFor` trong `lib/navigation.ts`; trang con mới thêm vào `SUB_PAGES`).
