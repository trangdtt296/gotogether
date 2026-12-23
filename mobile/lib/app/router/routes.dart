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
  // Màn hình chưa làm: đang dùng khung tạm (PlaceholderScreen)
  static const app18CapturePattern = '/missions/:missionId/capture';
  static String app18Capture(int missionId) => '/missions/$missionId/capture';
  static const app19ReviewPattern = '/missions/:missionId/review';
  static String app19Review(int missionId) => '/missions/$missionId/review';
  static const app20DonePattern = '/missions/:missionId/done';
  static String app20Done(int missionId) => '/missions/$missionId/done';
  static const app21FailedPattern = '/missions/:missionId/failed';
  static String app21Failed(int missionId) => '/missions/$missionId/failed';
  static const app22Passport = '/passport';

  /// APP-22 mở từ APP-15: cố định thành phố của nhóm, có nút quay lại, không có thanh tab.
  static const app22CityPassportPattern = '/cities/:cityId/passport';
  static String app22CityPassport(int cityId) => '/cities/$cityId/passport';
  static const app27Leaderboard = '/leaderboard';
  static const app28GroupRankPattern = '/leaderboard/groups/:groupId';
  static String app28GroupRank(int groupId, {int? seasonId}) =>
      '/leaderboard/groups/$groupId${seasonId == null ? '' : '?season=$seasonId'}';
  static const app23StampPattern = '/missions/:missionId/stamp';
  static String app23Stamp(int missionId) => '/missions/$missionId/stamp';
  static const app24AlbumPattern = '/groups/:groupId/album';
  static String app24Album(int groupId) => '/groups/$groupId/album';
  static const app25PosterPattern = '/cities/:cityId/poster';
  static String app25Poster(int cityId, {int? seasonId}) =>
      '/cities/$cityId/poster${seasonId == null ? '' : '?season=$seasonId'}';
  static const app26Collection = '/me/collection';
  static const app45CityStampsPattern = '/me/collection/cities/:cityId';
  static String app45CityStamps(int cityId) => '/me/collection/cities/$cityId';
  static const app31Proposals = '/me/proposals';

  /// APP-29: gửi mới; [app29Edit] sửa đề xuất "Cần bổ sung" (mở từ APP-44).
  static const app29Propose = '/me/proposals/new';
  static const app44ProposalPattern = '/me/proposals/:proposalId';
  static String app44Proposal(int proposalId) => '/me/proposals/$proposalId';
  static const app29EditPattern = '/me/proposals/:proposalId/edit';
  static String app29Edit(int proposalId) => '/me/proposals/$proposalId/edit';

  /// APP-30, mở từ APP-29 bằng `push<PlaceChoice>`.
  static const app30PlacePickerPattern = '/me/proposals/place/:cityId';
  static String app30PlacePicker(int cityId) => '/me/proposals/place/$cityId';
  static const app39Notifications = '/notifications';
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
  static const app43Support = '/settings/support';

  /// APP-43 mở với danh mục "Khác" chọn sẵn (APP-41 BR-04).
  static const app43SupportOther = '/settings/support?category=OTHER';

  /// APP-43 A3; máy chủ gửi `?id=` trong thông báo MSG-43-10 để mở sẵn báo cáo đó.
  static const app43MyReports = '/settings/support/reports';
  static const app51ChangePassword = '/settings/change-password';
}
