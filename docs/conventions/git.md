# Quy ước Git

## Nhánh
- `main` – bản ổn định, ứng với môi trường prod.
- `develop` – bản tích hợp, ứng với môi trường dev.
- Nhánh làm việc tạo từ `develop`: `feature/KAN-53-checkin`, `fix/KAN-61-checkin-radius`, `chore/KAN-100-source-base`.

Phần mô tả trong tên nhánh viết bằng tiếng Anh, chữ thường, nối bằng `-` ([naming.md](naming.md)).

## Commit (Conventional Commits + mã Jira)
```
<type>(<phạm vi>): KAN-xx <mô tả ngắn> (<mã SRS>)

feat(checkins): KAN-53 kiểm tra bán kính check-in (APP-17 BR-01)
fix(auth): KAN-26 sai thời gian hết hạn OTP (APP-04 V-02)
chore(ci): KAN-100 thêm workflow web
```
`type`: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `style`, `perf`.
`phạm vi`: tên tính năng (`auth`, `missions`…) hoặc `backend`, `mobile`, `web`, `ci`, `docs`.

## Pull Request
- 1 PR = 1 task Jira; tiêu đề giống commit chính.
- Điền đủ mẫu PR (mã Jira, mã SRS, AT đã test).
- CI phải xanh trước khi merge; dùng "Squash and merge".

## Không commit
- File `.env` thật, `env/prod.json`, khóa Firebase prod, keystore.
- Thư mục build: `build/`, `.next/`, `node_modules/`, `.dart_tool/`.
