/// APP-42 Cài đặt – docs/srs/APP-42.md
///
/// Khung: mới có mục "Tài khoản" (thông tin tài khoản, Đổi mật khẩu / Tạo mật khẩu) để vào APP-51 và
/// APP-48. Công tắc thông báo, liên kết Google, đăng xuất, xóa tài khoản và mục khác làm ở task APP-42.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App42SettingsScreen extends ConsumerWidget {
  const App42SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountSummaryProvider);
    // E1, E2: banner chung đầu màn hình (APP-47)
    ref.listenErrorBanner(
      accountSummaryProvider.select((a) => a.hasError ? ErrorBanner.fromError(a.error!) : null),
      onRetry: () => ref.refresh(accountSummaryProvider.future),
    );
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfacePage,
      appBar: const GtAppBar(title: 'Cài đặt'),
      body: ListView(
        padding: const EdgeInsets.all(GtSpace.s5),
        children: [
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
