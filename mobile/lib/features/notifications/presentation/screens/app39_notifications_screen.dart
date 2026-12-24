/// APP-39 Thông báo – docs/srs/APP-39.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/open_app_route.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/notifications/domain/notification_models.dart';
import 'package:gotogether/features/notifications/presentation/controllers/app39_notifications_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App39NotificationsScreen extends ConsumerWidget {
  const App39NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> reload() => ref.refresh(app39NotificationsControllerProvider.future).then((_) {});
    final controller = ref.read(app39NotificationsControllerProvider.notifier);
    // E1, E2: banner chung của APP-47, danh sách để rỗng
    ref.listenErrorBanner(
      app39NotificationsControllerProvider.select(
        (s) => s.hasError ? ErrorBanner.fromError(s.error!) : null,
      ),
      onRetry: reload,
    );
    final state = ref.watch(app39NotificationsControllerProvider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;

    Future<void> open(AppNotification item) async {
      ref.read(analyticsTrackerProvider).track('notif_open', {'type': item.type});
      unawaited(controller.markRead(item.id));
      if (item.route case final route?) await openAppRoute(GoRouter.of(context), route);
    }

    // STT 2: “Hôm nay”, “Trước đó”
    final rows = <Object>[];
    if (data != null) {
      String? group;
      for (final item in data.items) {
        final next = DateUtils.isSameDay(item.createdAt.toLocal(), DateTime.now())
            ? 'Hôm nay'
            : 'Trước đó';
        if (next != group) rows.add(group = next);
        rows.add(item);
      }
    }

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Thông báo',
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.app07Home),
        actions: [
          // STT 1: chỉ khi còn thông báo chưa đọc
          if (data != null && data.unreadCount > 0)
            GtTextLink(label: 'Đọc hết', onTap: () => unawaited(controller.markAllRead())),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            await reload();
          } on Object {
            // banner đã báo lỗi
          }
        },
        color: c.action,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
          itemCount: rows.isEmpty ? 1 : rows.length,
          itemBuilder: (context, index) {
            if (data == null) {
              return state.isLoading ? const GtSkeletonList() : const SizedBox.shrink();
            }
            // E3
            if (rows.isEmpty) {
              return const GtEmptyState(
                title: 'Chưa có thông báo nào.',
                description: 'Khi nhóm bạn hoạt động, thông báo sẽ hiện ở đây.',
                illustration: GtIcon(GtIconName.bell, size: 48),
              );
            }
            if (data.hasMore && index == rows.length - 1) {
              unawaited(Future.microtask(controller.loadMore));
            }
            return switch (rows[index]) {
              final String header => Padding(
                padding: const EdgeInsets.only(top: GtSpace.s2, bottom: GtSpace.s3),
                child: Text(header, style: GtTextStyles.labelLg.copyWith(color: c.textSecondary)),
              ),
              final AppNotification item => Padding(
                padding: const EdgeInsets.only(bottom: GtSpace.s3),
                child: _NotificationCard(item: item, onTap: () => unawaited(open(item))),
              ),
              _ => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }
}

/// STT 3: biểu tượng theo loại, nội dung, thời gian, chấm chưa đọc.
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      label: item.read ? null : 'Chưa đọc',
      child: GtCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GtIcon(_icon(item.type), color: item.read ? c.textSecondary : c.action),
            const SizedBox(width: GtSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thông báo gửi từ ADM-21 có tiêu đề riêng
                  if (item.title case final title?) ...[
                    Text(title, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
                    const SizedBox(height: GtSpace.s1),
                  ],
                  Text(
                    item.body,
                    style:
                        (item.read || item.title != null
                                ? GtTextStyles.bodySm
                                : GtTextStyles.labelLg)
                            .copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: GtSpace.s1),
                  Text(
                    _time(item.createdAt.toLocal()),
                    style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (!item.read) ...[
              const SizedBox(width: GtSpace.s2),
              Container(
                width: GtSpace.s2,
                height: GtSpace.s2,
                margin: const EdgeInsets.only(top: GtSpace.s1),
                decoration: BoxDecoration(color: c.action, shape: BoxShape.circle),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static GtIconName _icon(String type) => switch (type) {
    'MSG-14-10' ||
    'MSG-39-05' ||
    'MSG-39-06' ||
    'MSG-39-07' ||
    'MSG-39-08' ||
    'MSG-39-09' ||
    'MSG-39-10' ||
    'MSG-39-11' ||
    'MSG-39-13' ||
    'MSG-39-14' => GtIconName.group,
    'MSG-19-01' || 'MSG-39-12' => GtIconName.passport,
    _ => GtIconName.bell,
  };

  static String _time(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    return DateUtils.isSameDay(at, DateTime.now())
        ? '${two(at.hour)}:${two(at.minute)}'
        : '${two(at.day)}/${two(at.month)}/${at.year}';
  }
}
