/// APP-06 Xin quyền truy cập – docs/srs/APP-06.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app06_permissions_controller.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_step_header.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/permission_card.dart';
import 'package:material_ui/material_ui.dart';

class App06PermissionsScreen extends ConsumerStatefulWidget {
  const App06PermissionsScreen({super.key});

  @override
  ConsumerState<App06PermissionsScreen> createState() => _App06PermissionsScreenState();
}

class _App06PermissionsScreenState extends ConsumerState<App06PermissionsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // AC-03, BR-08: quay lại app (vd từ Cài đặt) thì đọc lại trạng thái quyền. Bỏ qua lúc hộp thoại
    // xin quyền vừa đóng (app cũng "quay lại"), vì kết quả đã cập nhật theo AC-01.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ref.read(app06PermissionsControllerProvider).requesting == null) {
          unawaited(_controller.refresh());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  App06PermissionsController get _controller =>
      ref.read(app06PermissionsControllerProvider.notifier);

  // AC-04, AC-05, A1
  Future<void> _start() async {
    final next = await _controller.finish();
    if (!mounted || next == null) return;
    context.go(next);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app06PermissionsControllerProvider);
    final c = context.gt;
    final busy = state.requesting != null;

    return PopScope(
      canPop: false,
      // AC-05: Back (Android) giống "Bắt đầu chơi", không quay lại APP-05
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) unawaited(_start());
      },
      child: Scaffold(
        backgroundColor: c.surfacePage,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    GtSpace.s6,
                    GtSpace.s4,
                    GtSpace.s6,
                    GtSpace.s4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // STT 1–3
                      const OnboardingStepHeader(
                        step: 2,
                        title: 'Sẵn sàng đi chơi',
                        description:
                            'GoTogether cần 3 quyền để chơi trọn vẹn. Bạn có thể đổi lại bất cứ lúc '
                            'nào trong Cài đặt của điện thoại.',
                      ),
                      const SizedBox(height: GtSpace.s6),
                      // STT 4–6: BR-10 câu giải thích lấy theo MSG-06-04, MSG-06-05; thẻ Thông báo
                      // dùng câu ở mục 6
                      for (final p in AppPermission.values) ...[
                        PermissionCard(
                          icon: _icon(p),
                          tone: _tone(p),
                          title: _title(p),
                          description: _description(p),
                          state: state.stateOf(p),
                          loading: state.loading,
                          requesting: state.requesting == p,
                          onAllow: busy || state.finishing ? null : () => _controller.request(p),
                          onOpenSettings: state.finishing ? null : _controller.openSettings,
                        ),
                        const SizedBox(height: GtSpace.s3),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s4),
                // STT 7, BR-02: luôn bấm được (trừ lúc hộp thoại hệ điều hành đang mở)
                child: GtButton(
                  label: 'Bắt đầu chơi',
                  isLoading: state.finishing,
                  onPressed: busy || state.finishing ? null : _start,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static GtIconName _icon(AppPermission p) => switch (p) {
    AppPermission.location => GtIconName.pin,
    AppPermission.camera => GtIconName.camera,
    AppPermission.notification => GtIconName.bell,
  };

  static GtTone _tone(AppPermission p) => switch (p) {
    AppPermission.location => GtTone.success,
    AppPermission.camera => GtTone.danger,
    AppPermission.notification => GtTone.info,
  };

  static String _title(AppPermission p) => switch (p) {
    AppPermission.location => 'Vị trí',
    AppPermission.camera => 'Camera',
    AppPermission.notification => 'Thông báo',
  };

  static String _description(AppPermission p) => switch (p) {
    AppPermission.location => msgBody(MsgCode.MSG_06_04),
    AppPermission.camera => msgBody(MsgCode.MSG_06_05),
    AppPermission.notification => 'Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.',
  };
}
