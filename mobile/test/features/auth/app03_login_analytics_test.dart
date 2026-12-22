import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_analytics.dart';

void main() {
  group('Sự kiện đo lường APP-03 (mục 13)', () {
    test('daysLeftUntil: số ngày còn lại làm tròn lên, không âm, null khi không có ngày', () {
      final now = DateTime.utc(2026, 12, 4, 10);
      expect(daysLeftUntil(null, now: now), isNull);
      expect(daysLeftUntil(now, now: now), 0);
      expect(daysLeftUntil(DateTime.utc(2026, 12, 5, 9), now: now), 1);
      expect(daysLeftUntil(DateTime.utc(2026, 12, 2), now: now), 0);
    });

    test('socialLoginParams: bỏ tham số không có giá trị', () {
      expect(socialLoginParams('success'), {'result': 'success'});
      expect(socialLoginParams('success', newAccount: true, hiddenEmail: false), {
        'result': 'success',
        'newAccount': true,
        'hiddenEmail': false,
      });
    });

    test('socialLoginEvent: mỗi nhà cung cấp một tên sự kiện', () {
      expect(
        socialLoginEvent(SocialProvider.google),
        isNot(socialLoginEvent(SocialProvider.apple)),
      );
    });

    test('loginViewParams: hasPendingLink chỉ đúng khi có link khác rỗng', () {
      final source = LoginSource.values.first;
      expect(loginViewParams(source, null)['hasPendingLink'], isFalse);
      expect(loginViewParams(source, '')['hasPendingLink'], isFalse);
      expect(loginViewParams(source, '/groups/1')['hasPendingLink'], isTrue);
      expect(loginViewParams(source, null)['source'], source.analyticsValue);
    });
  });
}
