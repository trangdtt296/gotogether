# ADR-001: Tech stack GoTogether

- **Trạng thái:** Đã chốt
- **Ngày:** 30/11/2026
- **Jira:** KAN-9

## Bối cảnh
MVP do 1 người làm, chạy local trước, không dùng Docker. Tham chiếu kiến trúc từ một backend Spring Boot 4 / Java 25 modular monolith đang chạy thực tế (đã làm sạch), làm gọn cho MVP. Áp dụng QĐ-65 (hoãn chức năng liên quan đến tiền) và QĐ-68 (chỉ đếm khuôn mặt trên app).

## Quyết định

| Phần | Công nghệ |
|---|---|
| App mobile | Flutter (Dart), build cả iOS và Android |
| Web (admin + trang công khai) | Next.js (TypeScript) |
| Backend | Spring Boot 4.1 / Java 25, 1 source dùng chung cho app và web |
| Database | PostgreSQL cài trực tiếp, xem bằng DBeaver. Ban đầu bản 16; từ 22/12/2026 dùng bản 19 ở máy dev, CI và Neon |
| Môi trường | 2 môi trường dev / prod; trước mắt code và build ở local |

**Build iOS:** trước mắt chạy trên iOS Simulator hoặc iPhone thật qua Xcode (cần máy Mac). Chưa đưa lên TestFlight / App Store nên chưa cần tài khoản Apple Developer trả phí.

### Backend
| Hạng mục | Lựa chọn |
|---|---|
| Kiến trúc | Modular monolith, package theo tính năng, Spring Modulith |
| Build | Gradle wrapper + version catalog |
| ORM / migration | Spring Data JPA (`ddl-auto: validate`, `open-in-view=false`) + Liquibase |
| Validate / mapping | Bean Validation, Lombok; DTO dùng `record`, đổi entity ↔ DTO viết tay (bỏ MapStruct ngày 04/12/2026: chưa dùng, thêm bước sinh code) |
| Xác thực | Spring Security + OAuth2 Resource Server, backend tự cấp JWT (access + refresh) |
| Phân quyền | Mặc định là cấm; `@PublicAccess` / `@AuthenticatedAccess` / `@RequiresPermission` |
| Lỗi | RFC 9457 `ProblemDetail` + thuộc tính `code` = mã MSG của SRS |
| Thời gian | Lưu UTC; tuần chơi tính theo giờ máy chủ (QĐ-50) |
| Lưu ảnh | Thư mục local (dev), S3-compatible (prod) |
| Email OTP | Ghi log (dev), SMTP (prod) |
| Push | Firebase Admin SDK (FCM) |
| Job định kỳ | `@Scheduled` + ShedLock |
| Tài liệu API | springdoc-openapi |
| Đếm khuôn mặt | Không làm ở backend trong MVP (QĐ-68); lưu số khuôn mặt app gửi lên |

### Mobile
Riverpod, go_router, dio, flutter_secure_storage, intl; Google ML Kit Face Detection (thêm khi làm APP-18); 2 flavor dev / prod.

### Web
Next.js App Router, TanStack Query, React Hook Form + Zod, TanStack Table, CSS Modules + CSS variables (token GT), Vitest.

### Kiểm thử
JUnit 5 + Mockito, ArchUnit + Spring Modulith test, flutter_test, Vitest + Testing Library; tên test chứa mã AT-xx của SRS. CI: GitHub Actions.

## Hệ quả
- Một ngôn ngữ hợp đồng chung: `contracts/openapi` và `contracts/messages`, sinh code cho Java / Dart / TS.
- Cần máy Mac để build iOS.
- Khi lên production sẽ cân nhắc thêm: kho S3 thật, SMTP, giám sát (OpenTelemetry / Prometheus).
