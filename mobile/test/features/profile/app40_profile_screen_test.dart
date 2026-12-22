import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/presentation/screens/app40_profile_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeProfileApi implements ProfileApi {
  _FakeProfileApi(this.result);

  final Future<MeOverview> Function() result;

  @override
  Future<MeOverview> getOverview() => result();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Future<MeOverview> Function() result) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: noProviderRetry,
      overrides: [profileApiProvider.overrideWithValue(_FakeProfileApi(result))],
      child: MaterialApp(theme: GtTheme.light(), home: const App40ProfileScreen()),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('APP-40: hiện tên, thành phố, tháng tham gia (giờ VN), 3 ô số, mục MVP', (
    tester,
  ) async {
    await _pump(
      tester,
      () async => MeOverview(
        // 31/10 17:30 UTC = 01/11 giờ Việt Nam
        joinedAt: DateTime.utc(2026, 10, 31, 17, 30),
        displayName: 'Minh Anh',
        cityName: 'Hà Nội',
        stampCount: 14,
        groupCount: 2,
        badgeCount: 4,
      ),
    );

    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('Hà Nội, tham gia từ 11/2026'), findsOneWidget);
    expect(find.byTooltip('Sửa hồ sơ'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Bộ sưu tập của tôi'), findsOneWidget);
    expect(find.text('Đề xuất nhiệm vụ'), findsOneWidget);
    expect(find.byTooltip('Cài đặt'), findsOneWidget);
    // BR-04, quyết định 04/12/2026: ẩn ở MVP
    for (final hidden in ['Vé của tôi', 'Chung kết mùa', 'Premium', 'Ví voucher']) {
      expect(find.text(hidden), findsNothing);
    }
    // BR-01: không hiện ngày sinh, giới tính
    expect(find.textContaining('Giới tính'), findsNothing);
  });

  testWidgets('E3: tài khoản mới chưa có thành phố, số liệu 0', (tester) async {
    await _pump(
      tester,
      () async => MeOverview(joinedAt: DateTime.utc(2026, 12, 2), displayName: 'An'),
    );

    expect(find.text('Tham gia từ 12/2026'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
  });

  testWidgets('E1, E2, MSG-40-02: tải lỗi thì 3 ô số hiện dấu gạch ngang, danh sách vẫn có', (
    tester,
  ) async {
    await _pump(
      tester,
      () async => throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(find.text('–'), findsNWidgets(3));
    expect(find.byTooltip('Cài đặt'), findsOneWidget);
  });
}
