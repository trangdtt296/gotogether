/// APP-42 Cài đặt – docs/srs/APP-42.md
///
/// Đợt 1: Thông báo (4 công tắc), Tài khoản (thông tin, Đổi / Tạo mật khẩu), Khác, Đăng xuất, số
/// phiên bản. Liên kết Google và Xóa tài khoản làm ở đợt 2. Không làm: dòng Apple (tạm bỏ đăng nhập
/// Apple, quyết định 08/12), Gói Premium (BR-12, QĐ-65), Báo cáo sự cố (chờ APP-43).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/open_legal_document.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/settings/presentation/controllers/app42_settings_controller.dart';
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
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfacePage,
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
              child: _AccountSection(account: value),
            ),
            AsyncError() => const GtCard(
              padding: EdgeInsets.zero,
              child: GtListTile(title: 'Tài khoản', subtitle: '–'),
            ),
            // Đang tải: khối skeleton đặt thẳng trên nền như trang chủ (HomeSkeleton), cùng cỡ thẻ 2 dòng
            _ => Semantics(
              label: 'Đang tải thông tin tài khoản',
              child: const GtSkeleton(height: 129, radius: GtRadius.md),
            ),
          },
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
          const SizedBox(height: GtSpace.s4),
          Center(
            child: Text(
              'Phiên bản ${ref.watch(appVersionProvider)}',
              style: GtTextStyles.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  /// A2: xác nhận MSG-42-03, xóa phiên, về APP-03.
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final msg = msgInfo(MsgCode.MSG_42_03);
    final buttons = msg.buttonLabels; // [Hủy, Đăng xuất]
    final confirmed = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: buttons.last,
      cancelLabel: buttons.first,
      icon: GtIconName.profile,
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    await ref.read(app42SettingsControllerProvider.notifier).logout();
    if (!context.mounted) return;
    context.go(Routes.app03Login, extra: const App03LoginArgs(source: LoginSource.logout));
  }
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
            for (final (i, t) in NotificationToggle.values.indexed) ...[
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
        child: const GtSkeleton(height: 4 * 64 + 3, radius: GtRadius.md),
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

/// STT 3: Hướng dẫn cách chơi (BR-04), Quyền truy cập, Điều khoản và quyền riêng tư.
class _OtherSection extends ConsumerWidget {
  const _OtherSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GtCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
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
        ],
      ),
    );
  }
}

/// STT 2, STT 9.
class _AccountSection extends ConsumerWidget {
  const _AccountSection({required this.account});

  final AccountSummary account;

  // A8, AC-09: APP-51; đổi thành công thì toast MSG-51-06
  Future<void> _changePassword(BuildContext context) async {
    final changed = await context.push<bool>(Routes.app51ChangePassword, extra: account.email);
    if (changed ?? false) showGtToast(msgBody(MsgCode.MSG_51_06));
  }

  // A9, AC-10: APP-48 với email điền sẵn và khóa; xong thì APP-50 hiện toast MSG-50-09
  Future<void> _createPassword(BuildContext context, WidgetRef ref) async {
    await context.push<void>(
      Routes.app48ForgotPassword,
      extra: App48Args(email: account.email, source: ForgotPasswordSource.createPassword),
    );
    // Tạo xong thì mục đổi thành "Đổi mật khẩu"
    ref.invalidate(accountSummaryProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = [account.username, account.email].whereType<String>().join(' · ');
    return Column(
      children: [
        // STT 2: chỉ để xem (BR-02)
        GtListTile(title: 'Tài khoản', subtitle: info.isEmpty ? '–' : info),
        const GtListDivider(indent: 0),
        // STT 9, BR-09
        if (account.hasPassword)
          GtListTile(title: 'Đổi mật khẩu', onTap: () => unawaited(_changePassword(context)))
        else
          GtListTile(
            title: 'Tạo mật khẩu',
            subtitle: 'Để đăng nhập bằng tên đăng nhập / email và mật khẩu',
            onTap: () => unawaited(_createPassword(context, ref)),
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
