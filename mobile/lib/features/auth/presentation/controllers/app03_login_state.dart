/// State của màn hình APP-03 Đăng nhập.
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';

part 'app03_login_state.freezed.dart';

@freezed
abstract class App03LoginState with _$App03LoginState {
  const factory App03LoginState({
    /// Dòng báo lỗi dưới ô thứ nhất (MSG-03-01).
    String? identifierError,

    /// Dòng báo lỗi dưới ô mật khẩu (MSG-03-02, 03, 05, 10).
    String? passwordError,

    /// Đang gửi đăng nhập bằng mật khẩu (BR-11).
    @Default(false) bool isSubmitting,

    /// Đang đăng nhập Google / Apple (BR-11).
    SocialProvider? socialInProgress,

    /// Banner đầu màn hình: mất mạng (MSG-47-01, E6) hoặc máy chủ lỗi (MSG-47-08, E8).
    ErrorBanner? banner,
  }) = _App03LoginState;

  const App03LoginState._();

  bool get isBusy => isSubmitting || socialInProgress != null;
}
