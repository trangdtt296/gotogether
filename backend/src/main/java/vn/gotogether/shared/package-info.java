/**
 * Hạ tầng dùng chung cho mọi module: cấu hình, bảo mật, xử lý lỗi, thời gian, lưu file (local /
 * S3), mail.
 *
 * <p>Module OPEN: các module nghiệp vụ được dùng mọi class bên trong. Chỉ đưa code vào đây khi có
 * từ 2 module trở lên cần dùng. Package này không được phụ thuộc vào module nghiệp vụ.
 */
@ApplicationModule(displayName = "Shared", type = ApplicationModule.Type.OPEN)
package vn.gotogether.shared;

import org.springframework.modulith.ApplicationModule;
