/// APP-31 Đề xuất của tôi – docs/srs/APP-31.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/controllers/app31_proposals_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// BR-03
const _badgeTarget = 5;

class App31ProposalsScreen extends ConsumerWidget {
  const App31ProposalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> reload() => ref.refresh(app31ProposalsProvider.future).then((_) {});
    // E1, E2: banner chung của APP-47, danh sách để rỗng (QĐ-16)
    ref
      ..listenErrorBanner(
        app31ProposalsProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
        onRetry: reload,
      )
      // Mục 11: proposals_view
      ..listen(app31ProposalsProvider, (previous, next) {
        final data = next.value;
        if (previous?.value == null && data != null) {
          ref.read(analyticsTrackerProvider).track('proposals_view', {'count': data.items.length});
        }
      });
    final state = ref.watch(app31ProposalsProvider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;

    // AC-01, AC-02: quay về thì lấy lại danh sách (vừa gửi, sửa hoặc rút)
    Future<void> open(String route) async {
      await context.push<void>(route);
      if (context.mounted) ref.invalidate(app31ProposalsProvider);
    }

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Đề xuất của tôi',
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.app40Profile),
        actions: [
          // STT 1
          GtIconButton(
            icon: GtIconName.plus,
            tooltip: 'Đề xuất nhiệm vụ',
            onPressed: () => unawaited(open(Routes.app29Propose)),
          ),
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
          itemCount: data == null || data.items.isEmpty ? 1 : data.items.length + 1,
          itemBuilder: (context, index) {
            if (data == null) {
              return state.isLoading ? const GtSkeletonList() : const SizedBox.shrink();
            }
            // E3
            if (data.items.isEmpty) {
              return GtEmptyState(
                title: 'Bạn chưa gửi đề xuất nào.',
                description: '',
                primaryAction: GtButton(
                  label: 'Gửi đề xuất',
                  onPressed: () => unawaited(open(Routes.app29Propose)),
                ),
              );
            }
            // STT 2
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: GtSpace.s3),
                child: Text(
                  '${data.items.length} đề xuất đã gửi',
                  style: GtTextStyles.labelLg.copyWith(color: c.textSecondary),
                ),
              );
            }
            final item = data.items[index - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: GtSpace.s3),
              child: _ProposalCard(
                item: item,
                approvedCount: data.approvedCount,
                onTap: () => unawaited(open(Routes.app44Proposal(item.id))),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// STT 3: tên, nhãn trạng thái (BR-01), ghi chú.
class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.item, required this.approvedCount, required this.onTap});

  final MyProposal item;
  final int approvedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final week = item.weekNo;
    final (String label, GtTone tone, GtIconName icon) = switch (item.status) {
      ProposalStatus.submitted => ('Đã gửi', GtTone.info, GtIconName.clock),
      ProposalStatus.needsInfo => ('Cần bổ sung', GtTone.danger, GtIconName.edit),
      ProposalStatus.approved => ('Đã duyệt', GtTone.success, GtIconName.check),
      ProposalStatus.scheduled => (
        week == null ? 'Đã lên lịch' : 'Đã lên lịch tuần $week',
        GtTone.success,
        GtIconName.calendar,
      ),
      ProposalStatus.rejected => ('Từ chối', GtTone.neutral, GtIconName.close),
    };
    return GtCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
          const SizedBox(height: GtSpace.s2),
          GtBadge(label: label, tone: tone, icon: icon),
          if (_note() case final note?) ...[
            const SizedBox(height: GtSpace.s2),
            Text(
              note,
              style: GtTextStyles.bodySm.copyWith(
                color: item.status == ProposalStatus.needsInfo ? c.dangerText : c.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String? _note() {
    final note = item.reviewerNote;
    final hasNote = note != null && note.isNotEmpty;
    final badge =
        'Huy hiệu: ${approvedCount.clamp(0, _badgeTarget)}/$_badgeTarget đề xuất được duyệt.';
    return switch (item.status) {
      ProposalStatus.submitted => 'Gửi ${_sentAt(item.submittedAt.toLocal())}',
      ProposalStatus.needsInfo => hasNote ? 'Admin: $note' : null,
      ProposalStatus.approved => badge,
      ProposalStatus.scheduled =>
        item.cityName == null || item.weekNo == null
            ? badge
            : 'Được dùng ở ${item.cityName}, tuần ${item.weekNo}. $badge',
      ProposalStatus.rejected => hasNote ? 'Lý do: $note' : null,
    };
  }

  static String _sentAt(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(at.hour)}:${two(at.minute)}';
    return DateUtils.isSameDay(at, DateTime.now())
        ? 'lúc $time hôm nay'
        : 'ngày ${two(at.day)}/${two(at.month)}/${at.year}';
  }
}
