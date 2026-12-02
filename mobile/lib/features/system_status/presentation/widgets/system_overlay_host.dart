import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:gotogether/design_system/widgets/gt_dialog.dart';
import 'package:gotogether/design_system/widgets/gt_network_banner.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Hiển thị banner hoặc hộp thoại APP-47 đè lên các màn hình sau khi rời APP-01 (APP-01 BR-12).
class SystemOverlayHost extends ConsumerWidget {
  const SystemOverlayHost({super.key, required this.currentPath, required this.child});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // APP-01 BR-12, APP-47 BR-09: không bao giờ hiện banner/hộp thoại APP-47 trên APP-01.
    if (currentPath == Routes.app01Splash) return child;

    final state = ref.watch(systemOverlayControllerProvider);
    final controller = ref.read(systemOverlayControllerProvider.notifier);
    final version = ref.watch(appVersionProvider);
    final activeCode = controller.activeOverlayMsgCode(version);

    return Stack(
      children: [
        child,
        if (activeCode == MsgCode.MSG_47_01 || activeCode == MsgCode.MSG_47_08)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _BannerOverlay(code: activeCode!, state: state, controller: controller),
          ),
        if (activeCode == MsgCode.MSG_47_02 ||
            activeCode == MsgCode.MSG_47_03 ||
            activeCode == MsgCode.MSG_47_04)
          _BlockingDialogOverlay(code: activeCode!, state: state, controller: controller),
        if (state.storeOpenFailed) _StoreErrorDialog(onClose: controller.dismissStoreError),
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
    final msg = msgCatalog[code]!;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      retryErrorText: state.bannerRetryFailed ? msgCatalog[MsgCode.MSG_47_06]!.body : null,
      onRetry: controller.retryBanner,
      onDismiss: controller.dismissBanner,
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
    final msg = msgCatalog[code]!;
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
          GestureDetector(
            onTap: isOptional ? controller.snoozeOptionalUpdate : null,
            child: ColoredBox(color: context.gt.surfaceScrim),
          ),
          _SystemDialogCard(
            icon: isMaintenance ? GtIconName.settings : GtIconName.bell,
            tone: isMaintenance ? GtTone.warning : GtTone.info,
            title: msg.title,
            body: body,
            primaryLabel: isMaintenance ? 'Thử lại' : 'Cập nhật',
            onPrimary: isMaintenance
                ? () => unawaited(controller.refreshConfig(userInitiated: true))
                : controller.openStore,
            secondaryLabel: isOptional ? 'Để sau' : null,
            onSecondary: isOptional ? controller.snoozeOptionalUpdate : null,
            footerText: isMaintenance && state.maintenanceRetryFailed
                ? msgCatalog[MsgCode.MSG_47_06]!.body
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
    final msg = msgCatalog[MsgCode.MSG_47_07]!;
    return Stack(
      children: [
        ColoredBox(color: context.gt.surfaceScrim),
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
