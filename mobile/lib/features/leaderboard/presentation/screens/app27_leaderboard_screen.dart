/// APP-27 Bảng xếp hạng – docs/srs/APP-27.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:gotogether/features/leaderboard/presentation/controllers/app27_leaderboard_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App27LeaderboardScreen extends ConsumerWidget {
  const App27LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // E1, E2: banner chung, danh sách để rỗng (QĐ-15, QĐ-16)
    ref.listenErrorBanner(
      app27LeaderboardProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(app27LeaderboardProvider.future),
    );
    final state = ref.watch(app27LeaderboardProvider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;
    final mine = data?.mine;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: const GtAppBar(title: 'Bảng xếp hạng', showBack: false),
      // STT 4
      bottomNavigationBar: mine == null ? null : _MyGroupBar(entry: mine),
      body: RefreshIndicator(
        // AC-02
        onRefresh: () => ref.refresh(app27LeaderboardProvider.future).then((_) {}, onError: (_) {}),
        color: c.action,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s5),
          children: [
            if (data == null && state.isLoading)
              const GtSkeletonList(count: 6)
            else if (data != null) ...[
              _Filters(data: data),
              const SizedBox(height: GtSpace.s4),
              AnimatedOpacity(
                duration: GtDurations.micro,
                opacity: state.isLoading ? 0.5 : 1,
                child: _Board(data: data),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// STT 1: chọn thành phố, mùa.
class _Filters extends ConsumerWidget {
  const _Filters({required this.data});

  final LeaderboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.read(leaderboardSelectionProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: _Picker(
            tooltip: 'Chọn thành phố',
            selected: data.cityId,
            options: data.cities,
            onSelected: selection.showCity,
          ),
        ),
        if (data.seasons.isNotEmpty) ...[
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: _Picker(
              tooltip: 'Chọn mùa',
              selected: data.seasonId,
              options: data.seasons,
              onSelected: (id) => selection.showSeason(data.cityId, id),
            ),
          ),
        ],
      ],
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    required this.tooltip,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String tooltip;
  final int? selected;
  final List<LeaderboardOption> options;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final name = options.where((o) => o.id == selected).firstOrNull?.name ?? '';
    return PopupMenuButton<int>(
      tooltip: tooltip,
      color: c.surfaceCard,
      position: PopupMenuPosition.under,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final o in options) PopupMenuItem(value: o.id, child: Text(o.name)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: GtSize.touchMin),
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          borderRadius: BorderRadius.circular(GtRadius.pill),
          border: Border.all(color: c.borderHairline, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
            ),
            RotatedBox(
              quarterTurns: 1,
              child: GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.data});

  final LeaderboardData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final city = data.cities.where((o) => o.id == data.cityId).firstOrNull?.name ?? '';
    final season = data.seasons.where((o) => o.id == data.seasonId).firstOrNull?.name ?? '';
    final rest = data.entries.skip(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // BR-09
        if (data.settling) ...[
          Container(
            padding: const EdgeInsets.all(GtSpace.s3),
            decoration: BoxDecoration(
              color: c.infoTint,
              borderRadius: BorderRadius.circular(GtRadius.md),
            ),
            child: Text(
              // tên mùa đã có chữ "Mùa"
              fillMsgParams(msgBody(MsgCode.MSG_27_02), {
                'x': season.replaceFirst(RegExp('^Mùa '), ''),
              }),
              style: GtTextStyles.bodySm.copyWith(color: c.infoText),
            ),
          ),
          const SizedBox(height: GtSpace.s4),
        ],
        // E3
        if (data.entries.isEmpty)
          GtEmptyState(title: 'Chưa có nhóm nào ghi điểm ở $city mùa này.', description: '')
        else ...[
          _Podium(top: data.entries.take(3).toList()),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: GtSpace.s4),
            // STT 3: từ hạng 4
            GtCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, e) in rest.indexed) ...[
                    if (i > 0) const GtListDivider(indent: GtSpace.s4),
                    _Row(entry: e, mine: e.groupId == data.mine?.groupId),
                  ],
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

// AC-01: APP-28 xem đúng mùa đang chọn ở bảng
void _open(BuildContext context, WidgetRef ref, int groupId) {
  final seasonId = ref.read(app27LeaderboardProvider).value?.seasonId;
  unawaited(context.push(Routes.app28GroupRank(groupId, seasonId: seasonId)));
}

/// STT 2: bục top 3, hạng 1 ở giữa và cao nhất.
class _Podium extends StatelessWidget {
  const _Podium({required this.top});

  final List<LeaderboardEntry> top;

  @override
  Widget build(BuildContext context) {
    Widget place(int index) => Expanded(
      child: index < top.length ? _Place(entry: top[index], place: index + 1) : const SizedBox(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        place(1),
        const SizedBox(width: GtSpace.s2),
        place(0),
        const SizedBox(width: GtSpace.s2),
        place(2),
      ],
    );
  }
}

class _Place extends ConsumerWidget {
  const _Place({required this.entry, required this.place});

  final LeaderboardEntry entry;
  final int place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final (height, color, on) = switch (place) {
      1 => (92.0, c.accent, c.textOnAccent),
      2 => (68.0, c.action, c.textOnBrand),
      _ => (52.0, c.surfaceInverse, c.textOnInverse),
    };
    return Semantics(
      button: true,
      label: 'Hạng $place, ${entry.name}, ${entry.points} điểm',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(GtRadius.md),
        onTap: () => _open(context, ref, entry.groupId),
        child: Column(
          children: [
            GtGroupAvatar(seed: entry.groupId, url: entry.avatarUrl, size: place == 1 ? 72 : 56),
            const SizedBox(height: GtSpace.s2),
            Text(
              entry.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
            ),
            Text(
              '${entry.points} điểm',
              style: GtTextStyles.caption.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: GtSpace.s2),
            Container(
              height: height,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(GtRadius.md)),
              ),
              child: Text('$place', style: GtTextStyles.displayLg.copyWith(color: on)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.entry, required this.mine});

  final LeaderboardEntry entry;

  /// Dòng nhóm của người dùng: tô nền để dễ tìm.
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return Material(
      color: mine ? c.actionTint : Colors.transparent,
      child: InkWell(
        onTap: () => _open(context, ref, entry.groupId),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s3),
          child: _Line(entry: entry),
        ),
      ),
    );
  }
}

/// Hạng, ảnh, tên, điểm. BR-06: không có tên thành viên.
class _Line extends StatelessWidget {
  const _Line({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            entry.rank?.toString() ?? '–',
            style: GtTextStyles.labelLg.copyWith(color: c.textSecondary),
          ),
        ),
        GtGroupAvatar(seed: entry.groupId, url: entry.avatarUrl, size: 40),
        const SizedBox(width: GtSpace.s3),
        Expanded(
          child: Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(width: GtSpace.s2),
        Text('${entry.points} điểm', style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
      ],
    );
  }
}

/// STT 4: thanh ghim nhóm của người dùng.
class _MyGroupBar extends ConsumerWidget {
  const _MyGroupBar({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s3),
      child: Semantics(
        label: 'Nhóm của bạn',
        child: GtCard(
          onTap: () => _open(context, ref, entry.groupId),
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s3),
          child: _Line(entry: entry),
        ),
      ),
    );
  }
}
