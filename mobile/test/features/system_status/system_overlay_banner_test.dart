import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Banner của một màn hình giả (thay cho `state.banner` của controller).
class _ScreenBanner extends Notifier<ErrorBanner?> {
  @override
  ErrorBanner? build() => null;

  // Hàm đặt giá trị cho rõ ý trong test, không dùng setter.
  // ignore: use_setters_to_change_properties
  void set(ErrorBanner? value) => state = value;
}

final _screenBanner = NotifierProvider<_ScreenBanner, ErrorBanner?>(_ScreenBanner.new);

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test(retry: noProviderRetry));

  SystemOverlayController overlay() => container.read(systemOverlayControllerProvider.notifier);
  SystemOverlayState state() => container.read(systemOverlayControllerProvider);

  group('Banner chung (APP-47 BR-02)', () {
    test('BR-01: banner mất mạng / máy chủ lỗi hiện MSG-47-01 / MSG-47-08', () {
      overlay().showBanner(ErrorBanner.network);
      expect(overlay().activeOverlayMsgCode('1.0.0'), MsgCode.MSG_47_01);

      overlay().showBanner(ErrorBanner.server);
      expect(overlay().activeOverlayMsgCode('1.0.0'), MsgCode.MSG_47_08);

      overlay().dismissBanner();
      expect(overlay().activeOverlayMsgCode('1.0.0'), isNull);
    });

    test('BR-02: "Thử lại" thành công thì ẩn banner', () async {
      var calls = 0;
      overlay().showBanner(ErrorBanner.network, onRetry: () async => calls++);

      await overlay().retryBanner();

      expect(calls, 1);
      expect(state().banner, isNull);
      expect(state().bannerRetryFailed, isFalse);
    });

    test('BR-02: thử lại mà màn hình báo lỗi mạng lần nữa thì giữ banner kèm MSG-47-06', () async {
      Future<void> retry() async {
        // Màn hình gửi lại: đầu lượt xóa banner, lỗi tiếp thì hiện lại
        overlay()
          ..dismissBanner()
          ..showBanner(ErrorBanner.network, onRetry: () async {});
      }

      overlay().showBanner(ErrorBanner.network, onRetry: retry);

      await overlay().retryBanner();

      expect(state().banner, ErrorBanner.network);
      expect(state().bannerRetryFailed, isTrue);
    });

    test('BR-02: thao tác thử lại ném lỗi thì giữ banner kèm MSG-47-06', () async {
      overlay().showBanner(ErrorBanner.server, onRetry: () async => throw StateError('x'));

      await overlay().retryBanner();

      expect(state().banner, ErrorBanner.server);
      expect(state().bannerRetryFailed, isTrue);
    });
  });

  group('listenErrorBanner', () {
    testWidgets('Banner của màn hình đổi thì banner chung hiện / ẩn theo', (tester) async {
      final container = ProviderContainer.test(retry: noProviderRetry);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              ref.listenErrorBanner(_screenBanner, onRetry: () async {});
              return const SizedBox();
            },
          ),
        ),
      );

      container.read(_screenBanner.notifier).set(ErrorBanner.network);
      await tester.pump();
      expect(container.read(systemOverlayControllerProvider).banner, ErrorBanner.network);
      expect(container.read(systemOverlayControllerProvider).retryAction, isNotNull);

      container.read(_screenBanner.notifier).set(null);
      await tester.pump();
      expect(container.read(systemOverlayControllerProvider).banner, isNull);
    });
  });
}
