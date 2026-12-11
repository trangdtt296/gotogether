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
    this.accountDeletionRequested = false,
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

  /// A3 của APP-42: vừa yêu cầu xóa tài khoản → toast MSG-42-05.
  final bool accountDeletionRequested;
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
// APP-48 Quên mật khẩu

/// Nguồn mở APP-48 (sự kiện `forgot_view`, mục 12).
enum ForgotPasswordSource {
  login('login'),
  lockPopup('lock_popup'),
  register('register'),
  resetExpired('reset_expired'),

  /// A4: "Quên mật khẩu hiện tại?" ở APP-51, đang đăng nhập.
  changePassword('change_password'),

  /// A4: "Tạo mật khẩu" ở APP-42, đang đăng nhập.
  createPassword('create_password');

  ForgotPasswordSource(this.analyticsValue);

  final String analyticsValue;

  /// A4: mở lúc đang đăng nhập (APP-51, APP-42): khóa ô Email, ẩn "Quay lại đăng nhập", hủy thì
  /// về đúng màn hình đã mở luồng.
  bool get signedIn => this == changePassword || this == createPassword;
}

class App48Args {
  const App48Args({this.email, this.source = ForgotPasswordSource.login});

  /// Chấp nhận [App48Args] hoặc chuỗi email (điền sẵn); kiểu khác dùng mặc định.
  factory App48Args.from(Object? extra) => switch (extra) {
    final App48Args args => args,
    final String email => App48Args(email: email),
    _ => const App48Args(),
  };

  /// Email điền sẵn (luồng chính bước 1).
  final String? email;
  final ForgotPasswordSource source;
}

// ---------------------------------------------------------------------------------------------
// APP-04 Nhập mã OTP

class App04OtpArgs {
  const App04OtpArgs({
    required this.sent,
    required this.flow,
    this.canChangeEmail = true,
    this.forgotSource = ForgotPasswordSource.login,
  });

  /// Mã vừa gửi ở APP-49 / APP-48.
  final OtpSent sent;
  final OtpFlow flow;

  /// Mục 6 STT 5: ẩn "Đổi email" khi mở từ APP-48 lúc đang đăng nhập (A4 của APP-48).
  final bool canChangeEmail;

  /// Luồng 2: nguồn mở APP-48, chuyển tiếp sang APP-50 để biết hủy / xong thì về đâu.
  final ForgotPasswordSource forgotSource;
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

// ---------------------------------------------------------------------------------------------
// APP-50 Đặt mật khẩu mới

class App50Args {
  const App50Args({
    required this.email,
    required this.session,
    this.source = ForgotPasswordSource.login,
  });

  /// Email của tài khoản (mục 6 STT 3), để điền sẵn ở APP-03 / APP-48.
  final String email;

  /// Phiên đặt lại dùng 1 lần, 10 phút (BR-04). Chỉ giữ trong bộ nhớ.
  final VerifyOtpResponse session;

  /// Nguồn mở APP-48 (A1, A2 của APP-50; A4 của APP-48).
  final ForgotPasswordSource source;
}
