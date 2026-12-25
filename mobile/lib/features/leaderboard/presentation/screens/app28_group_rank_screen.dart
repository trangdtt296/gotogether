/// APP-28 Chi tiết hạng nhóm – docs/srs/APP-28.md
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:gotogether/features/leaderboard/presentation/controllers/app28_group_rank_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

const double _barHeight = 120;
const double _barSlot = 32;

class App28GroupRankScreen extends ConsumerWidget {
  const App28GroupRankScreen({required this.groupId, super.key, this.seasonId});

  final int groupId;
  final int? seasonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = app28GroupRankProvider(groupId, seasonId);
    Future<void> reload() =>
        ref.refresh(app28GroupRankProvider(groupId, seasonId).future).then((_) {});
    // E1, E2: banner chung, nội dung để rỗng (QĐ-15, QĐ-16)
    ref.listenErrorBanner(
      provider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: reload,
    );
    final state = ref.watch(provider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Hạng của nhóm',
        showBack: true,
        // AC-01
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.app27Leaderboard),
      ),
      // A1
      bottomNavigationBar: data == null || !data.mine
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s3),
                child: GtButton(
                  label: 'Xem nhóm',
                  onPressed: () => unawaited(context.push(Routes.app15Group(data.groupId))),
                ),
              ),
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
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s5),
          children: [
            if (data == null && state.isLoading)
              const GtSkeletonList()
            else if (data != null) ...[
              _Header(data: data),
              const SizedBox(height: GtSpace.s4),
              _Stats(data: data),
              const SizedBox(height: GtSpace.s4),
              if (data.weeks.isNotEmpty) _Chart(data: data),
              // E3
              if (data.points == 0) ...[
                const SizedBox(height: GtSpace.s3),
                Text(
                  'Chưa có nhiệm vụ nào hoàn thành trong mùa này.',
                  textAlign: TextAlign.center,
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                ),
              ],
              const SizedBox(height: GtSpace.s4),
              // STT 4
              Text(
                'Cách tính: mỗi nhiệm vụ Dễ +${data.scoring.easy}, Vừa +${data.scoring.medium}, '
                'Khó +${data.scoring.hard}. Bằng điểm thì nhóm đạt mốc điểm sớm hơn xếp trên.',
                style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// STT 1. BR-01: chỉ tên, ảnh, số thành viên.
class _Header extends StatelessWidget {
  const _Header({required this.data});

  final GroupRankData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: Column(
        children: [
          GtGroupAvatar(seed: data.groupId, url: data.avatarUrl, size: 80),
          const SizedBox(height: GtSpace.s3),
          Text(
            data.name,
            textAlign: TextAlign.center,
            style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
          ),
          Text(
            '${data.memberCount} thành viên, ${data.cityName}',
            style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// STT 2: 3 ô số.
class _Stats extends StatelessWidget {
  const _Stats({required this.data});

  final GroupRankData data;

  @override
  Widget build(BuildContext context) {
    final rank = data.rank;
    return Row(
      children: [
        Expanded(
          child: _Stat(label: 'Hạng', value: rank == null ? '–' : '#$rank'),
        ),
        const SizedBox(width: GtSpace.s2),
        Expanded(
          child: _Stat(label: 'Điểm mùa', value: '${data.points}'),
        ),
        const SizedBox(width: GtSpace.s2),
        Expanded(
          child: _Stat(label: 'Tem', value: '${data.stampCount}'),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: GtCard(
        padding: const EdgeInsets.all(GtSpace.s3),
        child: Column(
          children: [
            Text(label, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
            Text(value, style: GtTextStyles.displaySm.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}

/// STT 3, BR-02: đủ các tuần của mùa; mùa dài thì cuộn ngang, mở ra ở tuần hiện tại.
class _Chart extends StatefulWidget {
  const _Chart({required this.data});

  final GroupRankData data;

  @override
  State<_Chart> createState() => _ChartState();
}

class _ChartState extends State<_Chart> {
  ScrollController? _scroll;
  double? _width;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Tạo một lần ở tuần cần xem. Đổi bề rộng khung (xoay màn hình) thì đưa lại về tuần đó; dựng lại
  /// vì lý do khác thì giữ chỗ người dùng đang cuộn.
  ScrollController _controllerFor(double width, double offset) {
    final scroll = _scroll ??= ScrollController(initialScrollOffset: offset);
    if (_width != null && _width != width) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients) scroll.jumpTo(offset);
      });
    }
    _width = width;
    return scroll;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final c = context.gt;
    final season = data.seasonName;
    final top = data.weeks.fold(0, (m, w) => math.max(m, w.points ?? 0));
    return GtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            season == null ? 'Điểm theo tuần' : 'Điểm theo tuần · $season',
            style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: GtSpace.s3),
          LayoutBuilder(
            builder: (context, box) {
              final slot = math.max(_barSlot, box.maxWidth / data.weeks.length);
              final current = data.currentWeekNo;
              // Đưa tuần hiện tại vào giữa khung; mùa đã xong thì xem từ tuần cuối
              final target = ((current ?? data.weeks.length) - 0.5) * slot - box.maxWidth / 2;
              final max = math.max(0, slot * data.weeks.length - box.maxWidth).toDouble();
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: _controllerFor(box.maxWidth, target.clamp(0, max).toDouble()),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final week in data.weeks)
                      SizedBox(
                        width: slot,
                        child: _Bar(week: week, top: top, current: week.weekNo == current),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.week, required this.top, required this.current});

  final GroupRankWeek week;
  final int top;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final points = week.points;
    // 0 điểm vẫn có một vạch mỏng ở chân (E3); tuần chưa tới để trống
    final height = points == null
        ? 0.0
        : math.max(3, top == 0 ? 0 : _barHeight * points / top).toDouble();
    return Semantics(
      label: points == null ? 'Tuần ${week.weekNo}, chưa tới' : 'Tuần ${week.weekNo}, $points điểm',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            points?.toString() ?? '',
            style: GtTextStyles.caption.copyWith(color: c.textSecondary),
          ),
          SizedBox(
            height: _barHeight,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: _barSlot - GtSpace.s2,
                height: height,
                decoration: BoxDecoration(
                  color: current ? c.action : c.action.withValues(alpha: 0.35),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(GtRadius.xs)),
                ),
              ),
            ),
          ),
          const SizedBox(height: GtSpace.s1),
          Text(
            'T${week.weekNo}',
            style: GtTextStyles.caption.copyWith(
              color: current ? c.actionText : c.textMuted,
              fontWeight: current ? FontWeight.w900 : null,
            ),
          ),
        ],
      ),
    );
  }
}
