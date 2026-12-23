import 'package:go_router/go_router.dart';
import 'package:gotogether/app/launch/app_launch.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/app/shell/main_tab_shell.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/screens/app03_login_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app04_otp_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app48_forgot_password_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app49_register_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app50_reset_password_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app52_register_credentials_screen.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/screens/app17_checkin_screen.dart';
import 'package:gotogether/features/checkins/presentation/screens/app18_capture_screen.dart';
import 'package:gotogether/features/checkins/presentation/screens/app19_review_screen.dart';
import 'package:gotogether/features/checkins/presentation/screens/app20_done_screen.dart';
import 'package:gotogether/features/checkins/presentation/screens/app21_failed_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app11_groups_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app12_create_group_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app13_invite_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app14_join_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app15_group_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app16_manage_screen.dart';
import 'package:gotogether/features/home/presentation/screens/app07_home_screen.dart';
import 'package:gotogether/features/leaderboard/presentation/screens/app27_leaderboard_screen.dart';
import 'package:gotogether/features/leaderboard/presentation/screens/app28_group_rank_screen.dart';
import 'package:gotogether/features/missions/presentation/screens/app09_mission_screen.dart';
import 'package:gotogether/features/notifications/presentation/screens/app39_notifications_screen.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app02_onboarding_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app05_profile_setup_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app06_permissions_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app22_passport_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app23_stamp_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app24_album_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app25_poster_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app26_collection_screen.dart';
import 'package:gotogether/features/passport/presentation/screens/app45_city_stamps_screen.dart';
import 'package:gotogether/features/profile/presentation/screens/app40_profile_screen.dart';
import 'package:gotogether/features/profile/presentation/screens/app41_edit_profile_screen.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/presentation/screens/app29_propose_screen.dart';
import 'package:gotogether/features/proposals/presentation/screens/app30_place_screen.dart';
import 'package:gotogether/features/proposals/presentation/screens/app31_proposals_screen.dart';
import 'package:gotogether/features/proposals/presentation/screens/app44_proposal_screen.dart';
import 'package:gotogether/features/settings/presentation/screens/app42_settings_screen.dart';
import 'package:gotogether/features/settings/presentation/screens/app51_change_password_screen.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:gotogether/features/support/presentation/screens/app43_my_reports_screen.dart';
import 'package:gotogether/features/support/presentation/screens/app43_support_screen.dart';
import 'package:gotogether/features/system_status/presentation/widgets/system_overlay_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Hiệu ứng mờ dần 200 ms khi chuyển màn chính; tắt nếu bật giảm chuyển động (NFR-03).
CustomTransitionPage<void> _fadePage(BuildContext context, GoRouterState state, Widget child) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
    child: GtPageBackground(child: child),
    transitionsBuilder: (context, animation, _, child) =>
        reduceMotion ? child : FadeTransition(opacity: animation, child: child),
  );
}

/// Route cần `extra` đúng kiểu [T]: thiếu hoặc sai kiểu (mở bằng link, app được hệ thống khôi phục,
/// hot restart) thì chuyển về [fallback] – màn hình bắt đầu luồng – thay vì lỗi ép kiểu.
GoRouterRedirect _requireExtra<T>(String fallback) =>
    (context, state) => state.extra is T ? null : fallback;

/// Nhóm của lượt làm nhiệm vụ đang mở (APP-17 qua query, APP-18 và APP-19 qua `extra`), để APP-47
/// BR-05 đưa người dùng về APP-17 sau bảo trì.
int? _missionGroupId(GoRouterState state) => switch (state.extra) {
  final App18Args args => args.groupId,
  (final App18Args args, _) => args.groupId,
  _ => int.tryParse(state.uri.queryParameters['groupId'] ?? ''),
};

/// Tab đang chọn theo đường dẫn của màn hình chính. Thêm nhánh khi có route của APP-22, APP-27.
MainTab _tabOf(String path) => switch (path) {
  Routes.app11Groups => MainTab.groups,
  Routes.app40Profile => MainTab.profile,
  Routes.app22Passport => MainTab.passport,
  Routes.app27Leaderboard => MainTab.leaderboard,
  _ => MainTab.thisWeek,
};

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // QĐ-72: APP-01 là màn khởi động của app; mở thẳng màn hình đã chọn trong lúc APP-01 còn hiện
  final launchPath = ref.read(launchPathProvider);
  return GoRouter(
    initialLocation: launchPath,
    // Đường dẫn gốc (vd link chỉ có tên miền) về màn hình mở app
    redirect: (context, state) => state.uri.path == '/' ? launchPath : null,
    routes: [
      ShellRoute(
        builder: (context, state, child) => SystemOverlayHost(
          currentPath: state.uri.path,
          missionGroupId: _missionGroupId(state),
          child: child,
        ),
        routes: [
          GoRoute(
            path: Routes.app02Onboarding,
            // APP-02 cách mở 2 (từ APP-42): context.push('${Routes.app02Onboarding}?source=settings').
            pageBuilder: (context, state) => _fadePage(
              context,
              state,
              App02OnboardingScreen(
                source: OnboardingSource.parse(state.uri.queryParameters['source']),
              ),
            ),
          ),
          GoRoute(
            path: Routes.app03Login,
            pageBuilder: (context, state) =>
                _fadePage(context, state, App03LoginScreen(args: App03LoginArgs.from(state.extra))),
          ),
          GoRoute(
            path: Routes.app48ForgotPassword,
            builder: (context, state) =>
                App48ForgotPasswordScreen(args: App48Args.from(state.extra)),
          ),
          GoRoute(
            path: Routes.app49Register,
            builder: (context, state) =>
                App49RegisterScreen(source: RegisterSource.from(state.extra)),
          ),
          GoRoute(
            path: Routes.app04Otp,
            redirect: _requireExtra<App04OtpArgs>(Routes.app03Login),
            builder: (context, state) => App04OtpScreen(args: state.extra! as App04OtpArgs),
          ),
          GoRoute(
            path: Routes.app52RegisterCredentials,
            redirect: _requireExtra<App52Args>(Routes.app49Register),
            builder: (context, state) =>
                App52RegisterCredentialsScreen(args: state.extra! as App52Args),
          ),
          GoRoute(
            path: Routes.app50ResetPassword,
            redirect: _requireExtra<App50Args>(Routes.app48ForgotPassword),
            builder: (context, state) => App50ResetPasswordScreen(args: state.extra! as App50Args),
          ),
          GoRoute(
            path: Routes.app05ProfileSetup,
            pageBuilder: (context, state) =>
                _fadePage(context, state, const App05ProfileSetupScreen()),
          ),
          GoRoute(
            path: Routes.app06Permissions,
            pageBuilder: (context, state) =>
                _fadePage(context, state, const App06PermissionsScreen()),
          ),
          // 5 màn hình chính dùng chung thanh điều hướng dưới (APP-07 BR-10). Tab chưa có màn hình
          // thì chưa thêm route.
          ShellRoute(
            pageBuilder: (context, state, child) => _fadePage(
              context,
              state,
              MainTabShell(current: _tabOf(state.uri.path), child: child),
            ),
            routes: [
              GoRoute(path: Routes.app07Home, builder: (context, state) => const App07HomeScreen()),
              GoRoute(
                path: Routes.app11Groups,
                builder: (context, state) => const App11GroupsScreen(),
              ),
              GoRoute(
                path: Routes.app22Passport,
                builder: (context, state) => const App22PassportScreen(),
              ),
              GoRoute(
                path: Routes.app27Leaderboard,
                builder: (context, state) => const App27LeaderboardScreen(),
              ),
              GoRoute(
                path: Routes.app40Profile,
                builder: (context, state) => const App40ProfileScreen(),
              ),
            ],
          ),
          GoRoute(
            path: Routes.app09MissionPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['missionId'] ?? '') == null
                ? Routes.app07Home
                : null,
            builder: (context, state) =>
                App09MissionScreen(missionId: int.parse(state.pathParameters['missionId']!)),
          ),
          GoRoute(
            path: Routes.app17CheckinPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['missionId'] ?? '') == null ||
                    int.tryParse(state.uri.queryParameters['groupId'] ?? '') == null
                ? Routes.app07Home
                : null,
            builder: (context, state) => App17CheckinScreen(
              missionId: int.parse(state.pathParameters['missionId']!),
              groupId: int.parse(state.uri.queryParameters['groupId']!),
            ),
          ),
          GoRoute(
            path: Routes.app18CapturePattern,
            redirect: _requireExtra<App18Args>(Routes.app07Home),
            builder: (context, state) => App18CaptureScreen(args: state.extra! as App18Args),
          ),
          GoRoute(
            path: Routes.app19ReviewPattern,
            redirect: _requireExtra<(App18Args, DualPhoto)>(Routes.app07Home),
            builder: (context, state) {
              final (args, photo) = state.extra! as (App18Args, DualPhoto);
              return App19ReviewScreen(args: args, photo: photo);
            },
          ),
          GoRoute(
            path: Routes.app20DonePattern,
            redirect: _requireExtra<App20Args>(Routes.app07Home),
            builder: (context, state) => App20DoneScreen(
              missionId: int.parse(state.pathParameters['missionId']!),
              args: state.extra! as App20Args,
            ),
          ),
          GoRoute(
            path: Routes.app21FailedPattern,
            redirect: _requireExtra<App21Args>(Routes.app07Home),
            builder: (context, state) => App21FailedScreen(args: state.extra! as App21Args),
          ),
          GoRoute(
            path: Routes.app22CityPassportPattern,
            redirect: (context, state) => int.tryParse(state.pathParameters['cityId'] ?? '') == null
                ? Routes.app22Passport
                : null,
            builder: (context, state) =>
                App22PassportScreen(cityId: int.parse(state.pathParameters['cityId']!)),
          ),
          GoRoute(
            path: Routes.app28GroupRankPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['groupId'] ?? '') == null
                ? Routes.app27Leaderboard
                : null,
            builder: (context, state) => App28GroupRankScreen(
              groupId: int.parse(state.pathParameters['groupId']!),
              seasonId: int.tryParse(state.uri.queryParameters['season'] ?? ''),
            ),
          ),
          GoRoute(
            path: Routes.app23StampPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['missionId'] ?? '') == null
                ? Routes.app22Passport
                : null,
            builder: (context, state) => App23StampScreen(
              missionId: int.parse(state.pathParameters['missionId']!),
              source: state.extra as String?,
            ),
          ),
          GoRoute(
            path: Routes.app24AlbumPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['groupId'] ?? '') == null
                ? Routes.app11Groups
                : null,
            builder: (context, state) =>
                App24AlbumScreen(groupId: int.parse(state.pathParameters['groupId']!)),
          ),
          GoRoute(
            path: Routes.app25PosterPattern,
            redirect: (context, state) => int.tryParse(state.pathParameters['cityId'] ?? '') == null
                ? Routes.app07Home
                : null,
            builder: (context, state) => App25PosterScreen(
              cityId: int.parse(state.pathParameters['cityId']!),
              seasonId: int.tryParse(state.uri.queryParameters['season'] ?? ''),
            ),
          ),
          GoRoute(
            path: Routes.app26Collection,
            builder: (context, state) => const App26CollectionScreen(),
          ),
          GoRoute(
            path: Routes.app45CityStampsPattern,
            redirect: (context, state) => int.tryParse(state.pathParameters['cityId'] ?? '') == null
                ? Routes.app26Collection
                : null,
            builder: (context, state) =>
                App45CityStampsScreen(cityId: int.parse(state.pathParameters['cityId']!)),
          ),
          GoRoute(
            path: Routes.app30PlacePickerPattern,
            redirect: (context, state) => int.tryParse(state.pathParameters['cityId'] ?? '') == null
                ? Routes.app31Proposals
                : null,
            builder: (context, state) => App30PlaceScreen(
              cityId: int.parse(state.pathParameters['cityId']!),
              initial: state.extra as PlaceChoice?,
            ),
          ),
          GoRoute(
            path: Routes.app29Propose,
            builder: (context, state) => const App29ProposeScreen(),
          ),
          GoRoute(
            path: Routes.app29EditPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['proposalId'] ?? '') == null
                ? Routes.app31Proposals
                : null,
            builder: (context, state) =>
                App29ProposeScreen(proposalId: int.parse(state.pathParameters['proposalId']!)),
          ),
          GoRoute(
            path: Routes.app31Proposals,
            builder: (context, state) => const App31ProposalsScreen(),
          ),
          // Sau '/me/proposals/new' để "new" không bị hiểu là mã đề xuất
          GoRoute(
            path: Routes.app44ProposalPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['proposalId'] ?? '') == null
                ? Routes.app31Proposals
                : null,
            builder: (context, state) =>
                App44ProposalScreen(proposalId: int.parse(state.pathParameters['proposalId']!)),
          ),
          GoRoute(
            path: Routes.app39Notifications,
            builder: (context, state) => const App39NotificationsScreen(),
          ),
          GoRoute(
            path: Routes.app12CreateGroup,
            builder: (context, state) => App12CreateGroupScreen(
              returnToCaller: state.uri.queryParameters['from'] == 'mission',
            ),
          ),
          GoRoute(
            path: Routes.app13InvitePattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['groupId'] ?? '') == null
                ? Routes.app11Groups
                : null,
            builder: (context, state) =>
                App13InviteScreen(groupId: int.parse(state.pathParameters['groupId']!)),
          ),
          GoRoute(path: Routes.app14Join, builder: (context, state) => const App14JoinScreen()),
          // Đặt sau '/groups/new' để "new" không bị hiểu là mã số nhóm
          GoRoute(
            path: Routes.app15GroupPattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['groupId'] ?? '') == null
                ? Routes.app11Groups
                : null,
            builder: (context, state) =>
                App15GroupScreen(groupId: int.parse(state.pathParameters['groupId']!)),
          ),
          GoRoute(
            path: Routes.app16ManagePattern,
            redirect: (context, state) =>
                int.tryParse(state.pathParameters['groupId'] ?? '') == null
                ? Routes.app11Groups
                : null,
            builder: (context, state) =>
                App16ManageScreen(groupId: int.parse(state.pathParameters['groupId']!)),
          ),
          GoRoute(
            path: Routes.app41EditProfile,
            builder: (context, state) => const App41EditProfileScreen(),
          ),
          GoRoute(
            path: Routes.app42Settings,
            builder: (context, state) => const App42SettingsScreen(),
          ),
          GoRoute(
            path: Routes.app43Support,
            builder: (context, state) => App43SupportScreen(
              initialCategory: SupportCategory.fromApi(state.uri.queryParameters['category']),
            ),
          ),
          GoRoute(
            path: Routes.app43MyReports,
            builder: (context, state) =>
                App43MyReportsScreen(reportId: int.tryParse(state.uri.queryParameters['id'] ?? '')),
          ),
          GoRoute(
            path: Routes.app51ChangePassword,
            builder: (context, state) => App51ChangePasswordScreen(
              email: state.extra is String ? state.extra! as String : null,
            ),
          ),
        ],
      ),
    ],
  );
}
