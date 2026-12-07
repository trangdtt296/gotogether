# Backend – Spring Boot 4.1 / Java 25

Modular monolith (Spring Modulith). Quy ước: [`../docs/conventions/backend.md`](../docs/conventions/backend.md).

## Chạy dev
Một lần: tạo database (xem README gốc mục 3.1).

Windows (PowerShell):
```powershell
.\gradlew.bat bootRun --args='--spring.profiles.active=dev'
```
macOS (Terminal):
```bash
./gradlew bootRun --args='--spring.profiles.active=dev'
```
- Health: http://localhost:8088/api/v1/public/health
- Swagger: http://localhost:8088/api/v1/swagger-ui.html
- Email OTP ở dev được ghi ra log (tìm dòng `[MAIL dev]`).

## Lệnh thường dùng
| Việc | Windows | macOS |
|---|---|---|
| Format code | `.\gradlew.bat spotlessApply` | `./gradlew spotlessApply` |
| Test + kiểm tra | `.\gradlew.bat check` | `./gradlew check` |
| Build bản prod (ra `build/libs/backend.jar`) | `.\gradlew.bat bootJar` | `./gradlew bootJar` |

Chạy bản prod: đặt biến trong `.env.prod.example`, rồi `java -jar build/libs/backend.jar --spring.profiles.active=prod`.

**macOS:** `spotlessApply` lỗi `NoSuchFieldError … endPositions` khi chạy Gradle bằng JDK mới hơn 25. Đặt JDK 25 (Gradle đã tự tải) trước khi chạy:
```bash
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
```

Lần đầu Gradle tự tải Gradle 9.1 và JDK 25 (cần mạng).

## Cấu trúc
```
src/main/java/vn/gotogether/
├── shared/        config · security · web (health, lỗi) · error (MsgCode sinh tự động) · persistence · time · mail · storage
└── <module>/      auth · users · cities · seasons · missions · groups · checkins · stamps · leaderboard ·
                   proposals · sponsors · notifications · moderation · settings · payments (phát triển sau)
src/main/resources/
├── application.yml · application-dev.yml · application-prod.yml
├── db/changelog/  master.yaml · baseline/ · <module>/ · dev-seed/
└── i18n/errors_vi.properties   (sinh từ contracts/messages – không sửa tay)
```

## Thêm một tính năng
1. Đọc `docs/srs/APP-xx.md` (hoặc `ADM-xx.md`) + `docs/srs/GoTogether_00_Quy-tac-chung.md`.
2. Tạo entity trong `<module>/domain`, migration trong `db/changelog/<module>/`, thêm vào `master.yaml`.
3. Repository → service → controller (`web/app` hoặc `web/admin`), DTO là `record`.
4. Lỗi nghiệp vụ: `throw new BusinessException(MsgCode.MSG_xx_yy, HttpStatus...)`.
5. Viết test theo AT-xx; chạy `.\gradlew.bat spotlessApply check`.
