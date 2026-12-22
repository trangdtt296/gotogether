/// Thông báo hiện khi chuyển về APP-03 từ màn hình khác (truyền qua `extra` của go_router).
///
/// - [sessionExpired]: toast MSG-01-04 (phiên hết hạn, APP-07 BR-14 / AuthInterceptor)
/// - [accountLocked]: popup MSG-01-05 (tài khoản bị khóa)
/// - [reconsentRequired]: cần đồng ý lại điều khoản (A10)
enum LoginNotice { sessionExpired, accountLocked, reconsentRequired }
