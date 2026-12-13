/// Đường dẫn màn hình, đặt tên theo mã SRS.
abstract final class Routes {
  static const app02Onboarding = '/onboarding';
  static const app03Login = '/login';
  static const app48ForgotPassword = '/forgot-password';
  static const app49Register = '/register';
  static const app04Otp = '/otp';
  static const app52RegisterCredentials = '/register/credentials';
  static const app50ResetPassword = '/reset-password';
  static const app05ProfileSetup = '/profile-setup';
  static const app06Permissions = '/permissions';
  static const app07Home = '/home';
  static const app11Groups = '/groups';
  static const app12CreateGroup = '/groups/new';
  static const app13InvitePattern = '/groups/:groupId/invite';
  static String app13Invite(int groupId) => '/groups/$groupId/invite';

  /// APP-14 chế độ nhập mã; link mời và QR mở `/join/<mã>` (cùng đường dẫn với trang web).
  static const app14Join = '/join';
  static const app14JoinCodePattern = '/join/:code';
  static const app40Profile = '/me';
  static const app41EditProfile = '/me/edit';
  static const app42Settings = '/settings';
  static const app51ChangePassword = '/settings/change-password';
}
