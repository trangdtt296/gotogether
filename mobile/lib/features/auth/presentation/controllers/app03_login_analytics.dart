/// Tên và tham số các sự kiện đo lường của APP-03 (mục 13).
library;

import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';

String loginResultName(LoginResponse res) => switch (res.result) {
  LoginResponse.pendingDeletion => 'pending_deletion',
  _ => 'success',
};

String loginFailureName(AppFailure f) {
  if (f.kind == FailureKind.network) return 'network_error';
  return switch (f.msgCode) {
    MsgCode.MSG_03_04 => 'password_locked',
    MsgCode.MSG_01_05 => 'account_locked',
    MsgCode.MSG_03_11 => 'device_rejected',
    MsgCode.MSG_03_10 => 'throttled',
    MsgCode.MSG_03_03 || MsgCode.MSG_03_05 => 'wrong_credentials',
    _ => 'server_error',
  };
}

/// Số ngày còn lại tới [purgeAfter] (sự kiện `account_restore`), làm tròn lên, không âm.
int? daysLeftUntil(DateTime? purgeAfter, {DateTime? now}) {
  if (purgeAfter == null) return null;
  final hours = purgeAfter.difference(now ?? DateTime.now()).inHours;
  return hours <= 0 ? 0 : (hours / 24).ceil();
}

/// Tên sự kiện kết quả đăng nhập Google / Apple.
String socialLoginEvent(SocialProvider provider) => switch (provider) {
  SocialProvider.google => 'login_google',
  SocialProvider.apple => 'login_apple',
};

/// Tham số `login_google` / `login_apple`: kết quả, tài khoản mới hay cũ, (Apple) có dùng email ẩn.
Map<String, Object?> socialLoginParams(String result, {bool? newAccount, bool? hiddenEmail}) => {
  'result': result,
  'newAccount': ?newAccount,
  'hiddenEmail': ?hiddenEmail,
};

/// Tham số sự kiện `login_view`: nguồn mở và có link đang chờ hay không.
Map<String, Object?> loginViewParams(LoginSource source, String? pendingLink) => {
  'source': source.analyticsValue,
  'hasPendingLink': pendingLink != null && pendingLink.isNotEmpty,
};
