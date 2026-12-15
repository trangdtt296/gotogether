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

  /// APP-09 A5: tạo nhóm xong thì quay lại màn đã mở APP-12.
  static const app12CreateGroupAndReturn = '/groups/new?from=mission';
  static const app09MissionPattern = '/missions/:missionId';
  static String app09Mission(int missionId) => '/missions/$missionId';
  static const app17CheckinPattern = '/missions/:missionId/checkin';
  static String app17Checkin(int missionId, int groupId) =>
      '/missions/$missionId/checkin?groupId=$groupId';
  static const app15GroupPattern = '/groups/:groupId';
  static String app15Group(int groupId) => '/groups/$groupId';
  static const app16ManagePattern = '/groups/:groupId/manage';
  static String app16Manage(int groupId) => '/groups/$groupId/manage';
  static const app13InvitePattern = '/groups/:groupId/invite';
  static String app13Invite(int groupId) => '/groups/$groupId/invite';

  static const app14Join = '/join';
  static const app40Profile = '/me';
  static const app41EditProfile = '/me/edit';
  static const app42Settings = '/settings';
  static const app51ChangePassword = '/settings/change-password';
}
