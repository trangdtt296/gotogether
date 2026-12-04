/// Tham số và kết quả khi điều hướng giữa các màn hình auth (truyền qua `extra` của go_router).
///
/// Đặt chung một file để màn hình không phải import lẫn nhau chỉ vì kiểu tham số.
library;

import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';

// ---------------------------------------------------------------------------------------------
// APP-03 Đăng nhập

/// Nguồn mở APP-03 (sự kiện `login_view`).
enum LoginSource {
  launch('launch'),
  onboarding('onboarding'),
  logout('logout'),
  resetPassword('reset_password');

  LoginSource(this.analyticsValue);

  final String analyticsValue;
}

class App03LoginArgs {
  const App03LoginArgs({
    this.source = LoginSource.launch,
    this.notice,
    this.prefillIdentifier,
    this.passwordResetDone = false,
  });

  /// Chấp nhận cả [LoginNotice] lẫn [App03LoginArgs]; kiểu khác (hoặc không có) dùng mặc định.
  factory App03LoginArgs.from(Object? extra) => switch (extra) {
    final App03LoginArgs args => args,
    final LoginNotice notice => App03LoginArgs(notice: notice),
    _ => const App03LoginArgs(),
  };

  final LoginSource source;

  /// Thông báo khi chuyển về APP-03: MSG-01-04 (toast) / MSG-01-05 (popup).
  final LoginNotice? notice;

  /// Điền sẵn ô thứ nhất (vd quay về từ APP-50).
  final String? prefillIdentifier;

  /// A6: đặt lại mật khẩu xong → toast MSG-50-03.
  final bool passwordResetDone;
}

// ---------------------------------------------------------------------------------------------
// APP-49 Đăng ký – Bước 1

/// Nguồn mở APP-49 (sự kiện `register_view`): từ APP-03, quay lại từ APP-04, phiên đăng ký hết hạn
/// ở APP-52 (MSG-52-09).
enum RegisterSource {
  login('login'),
  otp('otp'),
  registerExpired('register_expired');

  RegisterSource(this.analyticsValue);

  final String analyticsValue;

  static RegisterSource from(Object? extra) => extra is RegisterSource ? extra : login;
}

/// Kết quả APP-49 trả về APP-03 khi người dùng chọn đăng nhập / quên mật khẩu ở popup (E5, E12),
/// để APP-03 điền sẵn email.
class App49Result {
  const App49Result({required this.email, this.forgotPassword = false});

  final String email;

  /// `true`: mở APP-48 điền sẵn email (nút "Quên mật khẩu?" ở MSG-49-06).
  final bool forgotPassword;
}

// ---------------------------------------------------------------------------------------------
// APP-04 Nhập mã OTP

class App04OtpArgs {
  const App04OtpArgs({required this.sent, required this.flow, this.canChangeEmail = true});

  /// Mã vừa gửi ở APP-49 / APP-48.
  final OtpSent sent;
  final OtpFlow flow;

  /// Mục 6 STT 5: ẩn "Đổi email" khi mở từ APP-48 lúc đang đăng nhập (A4 của APP-48).
  final bool canChangeEmail;
}

// ---------------------------------------------------------------------------------------------
// APP-52 Đăng ký – Bước 2

class App52Args {
  const App52Args({required this.email, required this.session});

  /// Email đã xác thực ở APP-04 (BR-03), chỉ đọc.
  final String email;

  /// Phiên đăng ký dùng 1 lần, 30 phút (BR-12 của APP-04). Chỉ giữ trong bộ nhớ.
  final VerifyOtpResponse session;
}
