import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';

void main() {
  group('msg', () {
    test('msgBody điền tham số theo bảng MSG', () {
      expect(msgBody(MsgCode.MSG_04_04, {'email': 'a@b.vn'}), contains('a@b.vn'));
      expect(msgBody(MsgCode.MSG_04_04, {'email': 'a@b.vn'}), isNot(contains('{email}')));
    });

    test('msgInfo với mã không có trong danh mục thì báo lỗi lập trình', () {
      expect(() => msgInfo('MSG-00-00'), throwsArgumentError);
    });

    test('buttonLabels tách cột "Nút" theo dấu phẩy, bỏ khoảng trắng', () {
      const msg = MsgInfo(
        code: 'X',
        screen: 'APP-00',
        type: 'Lỗi',
        display: 'Popup',
        title: '',
        body: '',
        buttons: ' Để sau ,Khôi phục tài khoản, ',
      );
      expect(msg.buttonLabels, ['Để sau', 'Khôi phục tài khoản']);
    });
  });

  group('ErrorBanner', () {
    test('APP-47 BR-02: mất mạng → MSG-47-01, lỗi khác → MSG-47-08', () {
      expect(ErrorBanner.network.msgCode, MsgCode.MSG_47_01);
      expect(ErrorBanner.server.msgCode, MsgCode.MSG_47_08);
      expect(
        ErrorBanner.fromError(const AppFailure(kind: FailureKind.network)),
        ErrorBanner.network,
      );
      expect(ErrorBanner.fromError(const AppFailure(kind: FailureKind.server)), ErrorBanner.server);
      expect(ErrorBanner.fromError(StateError('x')), ErrorBanner.server);
    });
  });

  group('vn_time', () {
    test('QĐ-50: 17:30 UTC là 00:30 ngày hôm sau ở Việt Nam', () {
      final vn = toVietnamTime(DateTime.utc(2026, 12, 6, 17, 30));
      expect((vn.year, vn.month, vn.day, vn.hour, vn.minute), (2026, 12, 7, 0, 30));
      expect(formatDayMonthYear(vn), '07/12/2026');
    });

    test('Định dạng ngày giờ luôn đủ 2 chữ số', () {
      final d = DateTime(2026, 1, 5, 7, 3);
      expect((twoDigits(0), twoDigits(9), twoDigits(10)), ('00', '09', '10'));
      expect(formatHourMinute(d), '07:03');
      expect(formatDayMonth(d), '05/01');
      expect(formatDayMonthYear(d), '05/01/2026');
      expect(formatStampDate(d), '05.01.2026');
    });

    test('Hàm định dạng đọc thẳng các trường, không tự đổi múi giờ', () {
      final utc = DateTime.utc(2026, 12, 6, 17, 30);
      expect('${formatHourMinute(utc)} ${formatDayMonth(utc)}', '17:30 06/12');
      final vn = toVietnamTime(utc);
      expect('${formatHourMinute(vn)} ${formatDayMonth(vn)}', '00:30 07/12');
    });

    test('Tên thứ từ Thứ Hai (07/12/2026) đến Chủ nhật', () {
      expect(
        [for (var i = 0; i < 7; i++) weekdayLabel(DateTime(2026, 12, 7 + i))],
        ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'],
      );
    });

    test('Nhãn tem, ngày sinh giữ nguyên định dạng sau khi dùng hàm chung', () {
      expect(stampTimeLabel(DateTime(2026, 11, 21, 19, 5)), '19:05, Thứ Bảy 21.11.2026');
      expect(formatBirthDate(DateTime(2001, 3, 4)), '04/03/2001');
      expect(isoDate(DateTime(2001, 3, 4)), '2001-03-04');
    });
  });

  group('ClientPlatform', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('Theo nền tảng đang chạy, giá trị gửi API viết hoa', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(ClientPlatform.current, ClientPlatform.ios);
      expect(ClientPlatform.current.apiValue, 'IOS');
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(ClientPlatform.current.apiValue, 'ANDROID');
    });
  });
}
