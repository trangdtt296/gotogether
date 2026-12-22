import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:gotogether/design_system/widgets/gt_dialog.dart';
import 'package:gotogether/design_system/widgets/gt_network_banner.dart';
import 'package:gotogether/design_system/widgets/gt_toast.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Hiển thị banner chung hoặc hộp thoại APP-47 đè lên các màn hình của app.
class SystemOverlayHost extends ConsumerStatefulWidget {
  const SystemOverlayHost({
    super.key,
    required this.currentPath,
    required this.child,
    this.missionGroupId,
  });

  final String currentPath;

  /// Nhóm của lượt làm nhiệm vụ đang mở, nếu có (APP-47 BR-05).
  final int? missionGroupId;
  final Widget child;

  @override
  ConsumerState<SystemOverlayHost> createState() => _SystemOverlayHostState();
}

class _SystemOverlayHostState extends ConsumerState<SystemOverlayHost> with WidgetsBindingObserver {
  String? _shownCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncPath();
  }

  // APP-47 BR-05: controller cần biết màn hình đang mở để hoãn thông báo ở giữa luồng làm nhiệm vụ
  void _syncPath() {
    final path = widget.currentPath;
    final groupId = widget.missionGroupId;
    scheduleMicrotask(() {
      if (mounted) {
        ref.read(systemOverlayControllerProvider.notifier).setCurrentPath(path, groupId: groupId);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // APP-47 BR-08: quay lại màn hình trước mặt sau hơn 5 phút thì gọi lại cấu hình
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(systemOverlayControllerProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
        controller.onAppPaused();
      case AppLifecycleState.resumed:
        controller.onAppResumed();
      case AppLifecycleState.inactive || AppLifecycleState.hidden || AppLifecycleState.detached:
        break;
    }
  }

  @override
  void didUpdateWidget(SystemOverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Banner mạng / máy chủ thuộc màn hình vừa rời: chuyển màn thì ẩn, để "Thử lại" không chạy
    // thao tác của màn hình đã đóng.
    if (oldWidget.currentPath != widget.currentPath ||
        oldWidget.missionGroupId != widget.missionGroupId) {
      _syncPath();
    }
    if (oldWidget.currentPath != widget.currentPath) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(systemOverlayControllerProvider.notifier).dismissBanner();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(systemOverlayControllerProvider);
    // BR-05: hết bảo trì mà lượt làm nhiệm vụ đã bị hủy thì đưa người dùng về nhiệm vụ để làm lại
    ref.listen(systemOverlayControllerProvider, (_, next) {
      final missionId = next.voidedMissionId;
      if (missionId == null || (next.config?.maintenance.enabled ?? false)) return;
      final groupId = next.voidedGroupId;
      ref.read(systemOverlayControllerProvider.notifier).clearVoidedMission();
      // Làm lại từ check-in (APP-17); không biết nhóm thì về màn nhiệm vụ (APP-09)
      GoRouter.maybeOf(context)?.go(
        groupId == null ? Routes.app09Mission(missionId) : Routes.app17Checkin(missionId, groupId),
      );
    });
    final controller = ref.read(systemOverlayControllerProvider.notifier);
    final version = ref.watch(appVersionProvider);
    final activeCode = controller.activeOverlayMsgCode(version);
    if (activeCode != _shownCode) {
      _shownCode = activeCode;
      if (activeCode != null) {
        final path = widget.currentPath;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) controller.trackShown(activeCode, path);
        });
      }
    }

    return Stack(
      children: [
        widget.child,
        // Đầu màn hình: banner chung (nếu có) rồi tới các toast, toast không che banner
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (activeCode == MsgCode.MSG_47_01 || activeCode == MsgCode.MSG_47_08)
                  _BannerOverlay(code: activeCode!, state: state, controller: controller),
                const GtToastStack(),
              ],
            ),
          ),
        ),
        if (activeCode == MsgCode.MSG_47_02 ||
            activeCode == MsgCode.MSG_47_03 ||
            activeCode == MsgCode.MSG_47_04)
          Positioned.fill(
            child: _BlockingDialogOverlay(code: activeCode!, state: state, controller: controller),
          ),
        if (state.storeOpenFailed)
          Positioned.fill(child: _StoreErrorDialog(onClose: controller.dismissStoreError)),
      ],
    );
  }
}

class _BannerOverlay extends StatelessWidget {
  const _BannerOverlay({required this.code, required this.state, required this.controller});

  final String code;
  final SystemOverlayState state;
  final SystemOverlayController controller;

  @override
  Widget build(BuildContext context) {
    final msg = msgInfo(code);
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      retryErrorText: state.bannerRetryFailed ? msgBody(MsgCode.MSG_47_06) : null,
      onRetry: () {
        controller.trackAction(code, 'retry');
        unawaited(controller.retryBanner());
      },
      onDismiss: () {
        controller.trackAction(code, 'close');
        controller.dismissBanner();
      },
    );
  }
}

class _BlockingDialogOverlay extends StatelessWidget {
  const _BlockingDialogOverlay({required this.code, required this.state, required this.controller});

  final String code;
  final SystemOverlayState state;
  final SystemOverlayController controller;

  @override
  Widget build(BuildContext context) {
    final msg = msgInfo(code);
    final isMaintenance = code == MsgCode.MSG_47_02;
    final isOptional = code == MsgCode.MSG_47_04;
    final body = isMaintenance ? controller.formatMaintenanceBody() : msg.body;

    return PopScope(
      canPop: isOptional,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && isOptional) unawaited(controller.snoozeOptionalUpdate());
      },
      child: Stack(
        children: [
          // Nền tối phủ kín màn hình: chặn thao tác phía dưới (BR-03, BR-04); MSG-47-04 bấm ra ngoài thì đóng (AC-05)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isOptional ? controller.snoozeOptionalUpdate : null,
              child: ColoredBox(color: context.gt.surfaceScrim),
            ),
          ),
          _SystemDialogCard(
            icon: isMaintenance ? GtIconName.settings : GtIconName.bell,
            tone: isMaintenance ? GtTone.warning : GtTone.info,
            title: msg.title,
            body: body,
            primaryLabel: isMaintenance ? 'Thử lại' : 'Cập nhật',
            onPrimary: () {
              controller.trackAction(code, isMaintenance ? 'retry' : 'update');
              if (isMaintenance) {
                unawaited(controller.refreshConfig(userInitiated: true));
              } else {
                unawaited(controller.openStore());
              }
            },
            secondaryLabel: isOptional ? 'Để sau' : null,
            onSecondary: isOptional
                ? () {
                    controller.trackAction(code, 'later');
                    unawaited(controller.snoozeOptionalUpdate());
                  }
                : null,
            footerText: isMaintenance && state.maintenanceRetryFailed
                ? msgBody(MsgCode.MSG_47_06)
                : null,
          ),
        ],
      ),
    );
  }
}

class _StoreErrorDialog extends StatelessWidget {
  const _StoreErrorDialog({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final msg = msgInfo(MsgCode.MSG_47_07);
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: context.gt.surfaceScrim)),
        _SystemDialogCard(
          icon: GtIconName.warning,
          tone: GtTone.danger,
          title: msg.title,
          body: msg.body,
          primaryLabel: msg.buttons,
          onPrimary: onClose,
        ),
      ],
    );
  }
}

/// Hộp thoại APP-47 dựng trên GtDialogCard chung (nút chính ở trên, nút phụ ở dưới).
class _SystemDialogCard extends StatelessWidget {
  const _SystemDialogCard({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.footerText,
  });

  final GtIconName icon;
  final GtTone tone;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? footerText;

  @override
  Widget build(BuildContext context) {
    return GtDialogCard.centered(
      icon: icon,
      tone: tone,
      title: title,
      body: Text(body),
      primary: GtButton(label: primaryLabel, onPressed: onPrimary),
      secondary: secondaryLabel == null
          ? null
          : GtButton.secondary(label: secondaryLabel!, onPressed: onSecondary),
      footer: footerText == null ? null : Text(footerText!),
    );
  }
}
