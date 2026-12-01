# Quy ước Backend (Spring Boot)

## Cấu trúc
```
vn.gotogether
├── GoTogetherApplication
├── shared/          module OPEN – hạ tầng dùng chung (chỉ đưa vào khi ≥ 2 module cần)
└── <module>/        module CLOSED – auth, users, cities, seasons, missions, groups, checkins,
    │                stamps, leaderboard, proposals, sponsors, notifications, moderation, settings, payments
    ├── package-info.java   @ApplicationModule
    ├── api/                facade + event – thứ duy nhất module khác được gọi (@NamedInterface("api"))
    ├── web/app/            XxxAppController   → /api/v1/app/...   (APP-xx)
    ├── web/admin/          XxxAdminController → /api/v1/admin/... (ADM-xx)
    ├── service/            nghiệp vụ, @Transactional
    ├── domain/             @Entity, enum, quy tắc thuần
    ├── repository/         Spring Data + Specification
    ├── dto/request|response/   record
    └── mapper/             MapStruct
```

## Quy tắc phụ thuộc (ArchitectureTest + ModularityTest kiểm tra)
- `web → service → repository / domain`. Controller không import entity, repository.
- Module A chỉ gọi `B.api`. `shared` không phụ thuộc module nghiệp vụ.
- `@Entity` chỉ nằm trong `..domain..`.

## Code
| Chủ đề | Quy ước |
|---|---|
| Inject | `private final` + `@RequiredArgsConstructor` |
| Service | Class cụ thể `@Service`; chỉ tạo interface khi có ≥ 2 cài đặt hoặc là biên tích hợp |
| Entity | Kế thừa `BaseEntity`; `@Getter @Setter`; không `@Data`; quan hệ `@ManyToOne(fetch = LAZY)` |
| DTO | `record`, có Bean Validation |
| Danh sách | Luôn phân trang (`PageResponse`) |
| Lỗi nghiệp vụ | `throw new BusinessException(MsgCode.MSG_17_03, HttpStatus.UNPROCESSABLE_ENTITY)` |
| Thời gian | `Instant` / `OffsetDateTime`; lấy giờ qua bean `Clock`, không gọi `now()` trực tiếp |
| Tham số vận hành | Đọc từ cấu hình / bảng tham số (ADM-22), không ghi cứng |
| Truy vết | Comment `// APP-17 BR-01` tại chỗ xử lý quy tắc |

## Migration (Liquibase)
- `db/changelog/<module>/yyyyMMddHHmm-mo-ta.yaml`, mỗi file 1 changeset, id = tên file.
- Bắt buộc `rollback`; không sửa changeset đã chạy, muốn đổi thì thêm changeset mới.
- Dữ liệu mẫu: thư mục `dev-seed/`, `context: dev`.

## Test
- Unit: JUnit 5 + Mockito. Tên test chứa mã AT: `AT_04_APP17_ngoaiBanKinh_hienMsg17_03()`.
- `ModularityTest`, `ArchitectureTest` luôn phải xanh.
