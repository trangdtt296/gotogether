/// APP-02 Giới thiệu cách chơi – docs/srs/APP-02.md
library;

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/screens/app03_login_screen.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app02_onboarding_controller.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_page_content.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_page_physics.dart';
import 'package:material_ui/material_ui.dart';

class App02OnboardingScreen extends ConsumerStatefulWidget {
  const App02OnboardingScreen({super.key, this.source = OnboardingSource.launch});

  /// Cách mở 1 (launch) hoặc 2 (settings).
  final OnboardingSource source;

  @override
  ConsumerState<App02OnboardingScreen> createState() => _App02OnboardingScreenState();
}

class _App02OnboardingScreenState extends ConsumerState<App02OnboardingScreen> {
  final _pageController = PageController();
  final _anchor = OnboardingPageAnchor();
  bool _leaving = false;

  App02OnboardingControllerProvider get _provider =>
      app02OnboardingControllerProvider(widget.source);

  @override
  void initState() {
    super.initState();
    // Luồng chính bước 1 / E1: luôn bắt đầu từ trang 1.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(_provider.notifier).onPageShown(0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// AC-01, AC-02, AC-03, AC-07: chuyển trang có hiệu ứng trượt 300 ms (tắt nếu giảm chuyển động).
  void _goToPage(int index) {
    if (context.gtReduceMotion) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: GtEasing.standard,
      );
    }
  }

  /// Trang dừng hẳn: cập nhật mốc kéo (BR-03) và ghi onboarding_view nếu sang trang mới.
  bool _onScrollEnd(ScrollEndNotification n) {
    final page = (_pageController.page ?? 0).round();
    _anchor.page = page;
    if (page != ref.read(_provider)) ref.read(_provider.notifier).onPageShown(page);
    return false;
  }

  /// AC-04 (Bỏ qua), AC-05 (Bắt đầu), AC-06 (Đã hiểu).
  Future<void> _leave({required bool skipped}) async {
    if (_leaving) return;
    _leaving = true;
    final notifier = ref.read(_provider.notifier);
    await (skipped ? notifier.skip() : notifier.finish());
    if (!mounted) return;
    if (widget.source == OnboardingSource.launch) {
      // Cách mở 1: sang APP-03; link đang chờ mở (A4) vẫn giữ trong bộ nhớ máy.
      context.go(Routes.app03Login, extra: const App03LoginArgs(source: LoginSource.onboarding));
    } else {
      _backToSettings();
    }
  }

  /// Cách mở 2: quay lại APP-42 (trang trước trong ngăn điều hướng).
  void _backToSettings() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.app07Home);
    }
  }

  /// AC-07, AC-08 / BR-07: Back (Android), vuốt lùi từ mép trái (iOS).
  void _onBack() {
    final page = ref.read(_provider);
    if (page > 0) {
      _goToPage(page - 1);
    } else if (widget.source == OnboardingSource.settings) {
      _backToSettings();
    } else {
      // BR-07: cách mở 1, trang 1 → thoát app, thoát app (không còn APP-01, QĐ-72).
      unawaited(SystemNavigator.pop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(_provider);
    final isLast = page == onboardingPages.length - 1;
    final primaryLabel = !isLast
        ? 'Tiếp'
        : widget.source == OnboardingSource.launch
        ? 'Bắt đầu'
        : 'Đã hiểu';

    return PopScope(
      // Cho phép vuốt lùi hệ thống (iOS) khi trang 1 + mở từ Cài đặt; còn lại tự xử lý.
      canPop: page == 0 && widget.source == OnboardingSource.settings,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: context.gt.surfacePage,
        body: SafeArea(
          child: Semantics(
            explicitChildNodes: true,
            child: Column(
              children: [
                _SkipBar(visible: !isLast, onSkip: () => _leave(skipped: true)),
                Expanded(
                  child: Semantics(
                    sortKey: const OrdinalSortKey(0),
                    child: NotificationListener<ScrollEndNotification>(
                      onNotification: _onScrollEnd,
                      child: PageView.builder(
                        controller: _pageController,
                        physics: OnboardingPagePhysics(
                          anchor: _anchor,
                          parent: const BouncingScrollPhysics(),
                        ),
                        itemCount: onboardingPages.length,
                        itemBuilder: (_, i) => OnboardingPageContent(page: onboardingPages[i]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: GtSpace.s8),
                Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: OnboardingPageIndicator(
                    current: page,
                    count: onboardingPages.length,
                    controller: _pageController,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    GtSpace.s6,
                    GtSpace.s6,
                    GtSpace.s6,
                    GtSpace.s4,
                  ),
                  child: Semantics(
                    sortKey: const OrdinalSortKey(2),
                    child: GtButton(
                      label: primaryLabel,
                      onPressed: isLast ? () => _leave(skipped: false) : () => _goToPage(page + 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hàng trên cùng chứa nút "Bỏ qua" (STT 1): hiện ở trang 1, 2; ẩn ở trang 3 nhưng giữ chỗ
/// để hình minh họa không nhảy.
class _SkipBar extends StatelessWidget {
  const _SkipBar({required this.visible, required this.onSkip});

  final bool visible;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: GtSize.appbar,
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: GtSpace.s2),
          child: Visibility(
            visible: visible,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            // NFR riêng: đọc là "Bỏ qua giới thiệu", đứng sau nút chính trong thứ tự đọc.
            child: Semantics(
              sortKey: const OrdinalSortKey(3),
              label: 'Bỏ qua giới thiệu',
              button: true,
              onTap: visible ? onSkip : null,
              excludeSemantics: true,
              child: GtButton.ghost(label: 'Bỏ qua', onPressed: visible ? onSkip : null),
            ),
          ),
        ),
      ),
    );
  }
}
