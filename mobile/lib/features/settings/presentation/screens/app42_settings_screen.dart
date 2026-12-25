/// APP-42 Cài đặt – docs/srs/APP-42.md
///
/// Thông báo (4 công tắc), Tài khoản (thông tin, Đổi mật khẩu, liên kết Google), Hỗ trợ, Khác, Đăng
/// xuất, Xóa tài khoản, số phiên bản. Không làm: dòng Apple (tạm bỏ đăng nhập Apple, quyết định
/// 08/12), Gói Premium (BR-12, QĐ-65); MSG-42-04 chưa nhắc Premium, vé vì là phát triển sau (BR-12).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/open_legal_document.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/settings/presentation/controllers/app42_settings_controller.dart';
import 'package:gotogether/features/settings/presentation/widgets/app42_delete_account_sheet.dart';
import 'package:gotogether/features/settings/presentation/widgets/app42_design_sheet.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App42SettingsScreen extends ConsumerWidget {
  const App42SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountSummaryProvider);
    final state = ref.watch(app42SettingsControllerProvider);
    final controller = ref.read(app42SettingsControllerProvider.notifier);
    // E1, E2: banner chung đầu màn hình (APP-47)
    ref
      ..listenErrorBanner(
        accountSummaryProvider.select((a) => a.hasError ? ErrorBanner.fromError(a.error!) : null),
        onRetry: () => ref.refresh(accountSummaryProvider.future),
      )
      ..listenErrorBanner(
        app42SettingsControllerProvider.select((s) => s.banner),
        onRetry: controller.load,
      );

    return Scaffold(
      appBar: const GtAppBar(title: 'Cài đặt'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s5, GtSpace.s5, GtSpace.s8),
        children: [
          const _SectionTitle('Thông báo'),
          _NotificationSection(state: state, controller: controller),
          const SizedBox(height: GtSpace.s6),
          const _SectionTitle('Tài khoản'),
          switch (account) {
            AsyncData(:final value) => GtCard(
              padding: EdgeInsets.zero,
              child: _AccountSection(account: value, googleBusy: state.googleBusy),
            ),
            AsyncError() => const GtCard(
              padding: EdgeInsets.zero,
              child: GtListTile(title: 'Tài khoản', subtitle: '–'),
            ),
            // Đang tải: khối skeleton đặt thẳng trên nền như trang chủ (HomeSkeleton), cùng cỡ thẻ 2 dòng
            _ => Semantics(
              label: 'Đang tải thông tin tài khoản',
              child: const GtSkeleton(height: 3 * 64 + 2, radius: GtRadius.md),
            ),
          },
          const SizedBox(height: GtSpace.s6),
          const _SectionTitle('Hỗ trợ'),
          // STT 8, AC-08, BR-06
          GtCard(
            padding: EdgeInsets.zero,
            child: GtListTile(
              title: 'Báo cáo sự cố và Hỗ trợ',
              onTap: () => unawaited(context.push(Routes.app43Support)),
            ),
          ),
          const SizedBox(height: GtSpace.s6),
          const _SectionTitle('Khác'),
          const _OtherSection(),
          const SizedBox(height: GtSpace.s8),
          // STT 4, AC-03
          GtButton(
            label: 'Đăng xuất',
            variant: GtButtonVariant.secondary,
            isLoading: state.loggingOut,
            onPressed: () => unawaited(_logout(context, ref)),
          ),
          const SizedBox(height: GtSpace.s3),
          // STT 5, AC-04
          Center(
            child: GtButton.ghost(
              label: 'Xóa tài khoản',
              isLoading: state.preparingDeletion,
              onPressed: account.hasValue
                  ? () => unawaited(_delete(context, account.value!, controller))
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  /// A2: xác nhận MSG-42-03, xóa phiên, về APP-03.
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final msg = msgInfo(MsgCode.MSG_42_03);
    final buttons = msg.buttonLabels; // [Không, Có]
    final confirmed = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: buttons.last,
      cancelLabel: buttons.first,
      icon: GtIconName.profile,
      sideBySide: true,
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    await ref.read(app42SettingsControllerProvider.notifier).logout();
    if (!context.mounted) return;
    context.go(Routes.app03Login, extra: const App03LoginArgs(source: LoginSource.logout));
  }
}

/// A3: MSG-42-04 (đoạn chung, thêm câu cho trưởng nhóm, BR-07) → bảng xác thực lại → APP-03 kèm toast MSG-42-05.
Future<void> _delete(
  BuildContext context,
  AccountSummary account,
  App42SettingsController controller,
) async {
  final handovers = await controller.leadershipHandovers();
  if (handovers == null || !context.mounted) return;
  final msg = msgInfo(MsgCode.MSG_42_04);
  final buttons = msg.buttonLabels; // [Hủy, Tiếp tục]
  final confirmed = await showGtDialog(
    context,
    title: msg.title,
    body: [
      msg.body,
      for (final h in handovers)
        if (h.successorName case final successor?)
          msgBody(MsgCode.MSG_42_13, {'tên nhóm': h.groupName, 'tên người nhận': successor})
        else
          msgBody(MsgCode.MSG_42_14, {'tên nhóm': h.groupName}),
    ].join('\n\n'),
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.trash,
    tone: GtTone.danger,
  );
  if (!(confirmed ?? false) || !context.mounted) return;
  final deleted = await showDeleteAccountSheet(context, account);
  if (!deleted || !context.mounted) return;
  context.go(Routes.app03Login, extra: const App03LoginArgs(accountDeletionRequested: true));
}

/// STT 1, AC-01, BR-01, BR-08.
class _NotificationSection extends StatelessWidget {
  const _NotificationSection({required this.state, required this.controller});

  final App42State state;
  final App42SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final settings = state.notifications;
    final Widget card;
    if (settings != null) {
      card = GtCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // QĐ-65, chốt 21/12/2026: MVP ẩn công tắc "Sự kiện và vé" (vẫn gửi đủ 4 giá trị lên máy chủ)
            for (final (i, t)
                in NotificationToggle.values
                    .where((t) => t != NotificationToggle.eventTicket)
                    .indexed) ...[
              if (i > 0) const GtListDivider(indent: 0),
              GtListTile(
                title: t.label,
                onTap: () => unawaited(controller.toggle(t, !t.valueOf(settings))),
                trailing: ExcludeSemantics(
                  child: GtSwitch(
                    value: t.valueOf(settings),
                    onChanged: (v) => unawaited(controller.toggle(t, v)),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    } else if (state.notificationsLoading) {
      card = Semantics(
        label: 'Đang tải cài đặt thông báo',
        child: const GtSkeleton(height: 3 * 64 + 2, radius: GtRadius.md),
      );
    } else {
      // Tải lỗi: banner đã hiện (E1, E2); chạm dòng này để tải lại
      card = GtCard(
        padding: EdgeInsets.zero,
        child: GtListTile(
          title: 'Chưa tải được cài đặt thông báo',
          subtitle: 'Chạm để thử lại',
          onTap: () => unawaited(controller.load()),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        card,
        Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s1, GtSpace.s2, GtSpace.s1, 0),
          child: Text(
            // BR-08: nhóm thông báo luôn gửi, không có công tắc
            'Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.',
            style: GtTextStyles.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// STT 13: Giao diện (A11, BR-14). STT 3: Hướng dẫn cách chơi (BR-04), Quyền truy cập, Điều khoản và quyền riêng tư.
class _OtherSection extends ConsumerWidget {
  const _OtherSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GtCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          GtListTile(
            title: 'Giao diện',
            subtitle: ref.watch(appDesignProvider).label,
            onTap: () => unawaited(showDesignSheet(context)),
          ),
          const GtListDivider(indent: 0),
          GtListTile(
            title: 'Hướng dẫn cách chơi',
            onTap: () => unawaited(context.push('${Routes.app02Onboarding}?source=settings')),
          ),
          const GtListDivider(indent: 0),
          GtListTile(
            title: 'Quyền truy cập',
            subtitle: 'Vị trí, máy ảnh, thông báo',
            onTap: () => unawaited(ref.read(appPermissionsProvider).openSettings()),
          ),
          const GtListDivider(indent: 0),
          GtListTile(
            title: 'Điều khoản và quyền riêng tư',
            trailing: GtIcon(
              GtIconName.externalLink,
              size: GtSize.iconSm,
              color: context.gt.textSecondary,
            ),
            onTap: () => unawaited(openLegalDocument(context, LegalDocumentType.termsPrivacy)),
          ),
          const GtListDivider(indent: 0),
          GtListTile(
            title: 'Phiên bản',
            trailing: Text(
              ref.watch(appVersionProvider),
              style: GtTextStyles.bodyMd.copyWith(color: context.gt.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// STT 2, STT 9.
class _AccountSection extends ConsumerWidget {
  const _AccountSection({required this.account, required this.googleBusy});

  final AccountSummary account;
  final bool googleBusy;

  // AC-02, A1
  Future<void> _linkGoogle(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(app42SettingsControllerProvider.notifier).linkGoogle();
    if (!context.mounted) return;
    await _show(context, result);
  }

  // AC-05, A4: chưa có mật khẩu và đây là liên kết cuối cùng thì MSG-42-07
  Future<void> _unlinkGoogle(BuildContext context, WidgetRef ref) async {
    if (!account.canUnlinkGoogle) {
      showGtToast(msgBody(MsgCode.MSG_42_07), tone: GtTone.warning);
      return;
    }
    final msg = msgInfo(MsgCode.MSG_42_06);
    final buttons = msg.buttonLabels; // [Hủy, Hủy liên kết]
    final confirmed = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: buttons.last,
      cancelLabel: buttons.first,
      icon: GtIconName.link,
      tone: GtTone.danger,
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    final result = await ref.read(app42SettingsControllerProvider.notifier).unlinkGoogle();
    if (!context.mounted) return;
    await _show(context, result);
  }

  Future<void> _show(BuildContext context, GoogleLinkResult result) async {
    switch (result) {
      case GoogleLinkDone(:final toastCode?):
        showGtToast(msgBody(toastCode));
      case GoogleLinkDone():
        break;
      case GoogleLinkError(msgCode: MsgCode.MSG_42_07):
        showGtToast(msgBody(MsgCode.MSG_42_07), tone: GtTone.warning);
      case GoogleLinkError(msgCode: MsgCode.MSG_03_07):
        await showLoginErrorDialog(context, MsgCode.MSG_03_07);
      case GoogleLinkError(:final msgCode):
        final msg = msgInfo(msgCode);
        await showGtDialog(
          context,
          title: msg.title,
          body: msg.body,
          confirmLabel: msg.buttonLabels.first,
          icon: GtIconName.warning,
          tone: GtTone.danger,
        );
    }
  }

  // A8, AC-09: APP-51; đổi thành công thì toast MSG-51-06
  Future<void> _changePassword(BuildContext context) async {
    final changed = await context.push<bool>(Routes.app51ChangePassword, extra: account.email);
    if (changed ?? false) showGtToast(msgBody(MsgCode.MSG_51_06));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // STT 2: chỉ để xem (BR-02). Ảnh và tên nằm ở tab "Hồ sơ" (APP-40) nên không lặp lại ở đây
        GtListTile(title: 'Email', subtitle: account.email ?? '–'),
        if (account.hasPassword && account.username != null) ...[
          const GtListDivider(indent: 0),
          GtListTile(title: 'Tên đăng nhập', subtitle: account.username),
        ],
        const GtListDivider(indent: 0),
        // STT 9, BR-09: chỉ tài khoản đã có mật khẩu mới thấy "Đổi mật khẩu"
        if (account.hasPassword) ...[
          GtListTile(title: 'Đổi mật khẩu', onTap: () => unawaited(_changePassword(context))),
          const GtListDivider(indent: 0),
        ],
        // STT 10, AC-02, AC-05
        GtListTile(
          title: 'Google',
          // Cùng email với tài khoản thì không lặp lại
          subtitle: !account.googleLinked
              ? 'Chưa liên kết'
              : (account.googleEmail == null || account.googleEmail == account.email)
              ? 'Đã liên kết'
              : account.googleEmail,
          // Google là cách đăng nhập duy nhất (chưa có mật khẩu, 1 liên kết): ẩn "Hủy liên kết"
          trailing: account.googleLinked
              ? (account.canUnlinkGoogle
                    ? GtButton.ghost(
                        label: 'Hủy liên kết',
                        isLoading: googleBusy,
                        onPressed: () => unawaited(_unlinkGoogle(context, ref)),
                      )
                    : null)
              : GtButton.ghost(
                  label: 'Liên kết',
                  isLoading: googleBusy,
                  onPressed: () => unawaited(_linkGoogle(context, ref)),
                ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: GtSpace.s1, bottom: GtSpace.s2),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: GtTextStyles.caption.copyWith(
            color: context.gt.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
