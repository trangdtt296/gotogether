import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/time/vn_time.dart';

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
