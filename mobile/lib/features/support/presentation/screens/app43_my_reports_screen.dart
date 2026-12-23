/// APP-43 A3 "Báo cáo của tôi" – docs/srs/APP-43.md
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/support/data/support_api.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:gotogether/features/support/presentation/widgets/support_status_badge.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App43MyReportsScreen extends ConsumerWidget {
  const App43MyReportsScreen({super.key, this.reportId});

  /// Báo cáo mở sẵn khi vào từ thông báo MSG-43-10.
  final int? reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> reload() => ref.refresh(mySupportReportsProvider.future).then((_) {});
    // E1, E2 của APP-47
    ref.listenErrorBanner(
      mySupportReportsProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: reload,
    );
    final state = ref.watch(mySupportReportsProvider);
    final items = state.value?.items;
    final c = context.gt;
    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Báo cáo của tôi',
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.app42Settings),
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
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (items == null) ...[
                if (state.isLoading) const GtSkeletonList(),
              ] else if (items.isEmpty)
                const GtEmptyState(
                  title: 'Bạn chưa gửi báo cáo nào.',
                  description: 'Báo cáo bạn gửi và phản hồi của đội vận hành sẽ hiện ở đây.',
                )
              else
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: GtSpace.s3),
                    child: _ReportCard(
                      key: ValueKey(item.id),
                      report: item,
                      initiallyOpen: item.id == reportId,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bấm để mở nội dung đã gửi và phản hồi (chỉ đọc).
class _ReportCard extends StatefulWidget {
  const _ReportCard({required this.report, required this.initiallyOpen, super.key});

  final MySupportReport report;
  final bool initiallyOpen;

  @override
  State<_ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<_ReportCard> {
  late bool _open = widget.initiallyOpen;

  @override
  void initState() {
    super.initState();
    if (widget.initiallyOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Scrollable.ensureVisible(context).ignore();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final report = widget.report;
    final reply = report.responseText;
    final meta = GtTextStyles.bodySm.copyWith(color: c.textSecondary);
    return Semantics(
      expanded: _open,
      child: GtCard(
        onTap: () => setState(() => _open = !_open),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.category.label,
                    style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(width: GtSpace.s2),
                RotatedBox(
                  quarterTurns: _open ? 3 : 1,
                  child: GtIcon(
                    GtIconName.chevronRight,
                    size: GtSize.iconSm,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: GtSpace.s2),
            Wrap(
              spacing: GtSpace.s2,
              runSpacing: GtSpace.s1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SupportStatusBadge(status: report.status),
                Text('Gửi ${_time(report.submittedAt)}', style: meta),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: GtSpace.s3),
              Text(report.description, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
              const SizedBox(height: GtSpace.s3),
              if (reply == null)
                Text('Chưa có phản hồi.', style: meta)
              else
                Container(
                  padding: const EdgeInsets.all(GtSpace.s3),
                  decoration: BoxDecoration(
                    color: c.surfaceSunken,
                    borderRadius: BorderRadius.circular(GtRadius.sm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Phản hồi của đội GoTogether',
                        style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                      ),
                      if (report.respondedAt case final at?) Text(_time(at), style: meta),
                      const SizedBox(height: GtSpace.s2),
                      Text(reply, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String _time(DateTime utc) {
    final at = utc.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(at.hour)}:${two(at.minute)}, ${two(at.day)}/${two(at.month)}/${at.year}';
  }
}
