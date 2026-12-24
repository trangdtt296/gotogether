/// APP-22 Hộ chiếu của tôi – docs/srs/APP-22.md
///
/// MVP (BR-10): chỉ 3 ô thường mỗi tuần; cột tem hiếm làm sau cùng Premium. Nút "Poster mùa của
/// tôi" (BR-09) hiện khi đủ số tem tối thiểu (APP-25 BR-01).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app22_passport_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

const double _stampSize = 64;
const double _emptyStampSize = 84;

class App22PassportScreen extends ConsumerWidget {
  const App22PassportScreen({super.key, this.cityId});

  /// null: tab Hộ chiếu (chọn được thành phố, mùa). Có giá trị: mở từ APP-15, cố định thành phố
  /// của nhóm và mùa đang diễn ra.
  final int? cityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // V-01, E1, E2: banner chung, lưới để rỗng (QĐ-15, QĐ-16)
    final provider = cityId == null ? app22PassportProvider : cityPassportProvider(cityId!);
    Future<void> reload() =>
        (cityId == null
                ? ref.refresh(app22PassportProvider.future)
                : ref.refresh(cityPassportProvider(cityId!).future))
            .then((_) {});
    ref.listenErrorBanner(
      provider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: reload,
    );
    final state = ref.watch(provider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      body: RefreshIndicator(
        // AC-05
        onRefresh: () async {
          try {
            await reload();
          } on Object {
            // banner đã báo lỗi
          }
        },
        color: c.action,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _Cover(data: data, fixed: cityId != null),
            if (data == null && state.isLoading)
              const Padding(padding: EdgeInsets.all(GtSpace.s5), child: GtSkeletonList())
            else if (data != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s4, GtSpace.s5, GtSpace.s8),
                child: AnimatedOpacity(
                  duration: GtDurations.micro,
                  opacity: state.isLoading ? 0.5 : 1,
                  child: data.stampCount == 0 ? _Empty(data: data) : _Weeks(data: data),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bìa hộ chiếu: tên, mùa, thành phố, ô số (STT 1–3).
class _Cover extends ConsumerWidget {
  const _Cover({required this.data, required this.fixed});

  final PassportData? data;

  /// Mở từ APP-15: có nút quay lại, thành phố và mùa chỉ để xem.
  final bool fixed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final d = data;
    final on = c.textOnInverse;
    final season = d?.seasons.where((s) => s.id == d.seasonId).firstOrNull;
    final city = d?.cities.where((o) => o.id == d.cityId).firstOrNull;
    return ColoredBox(
      color: c.surfaceInverse,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s4, GtSpace.s5, GtSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (fixed) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: GtBackButton(
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go(Routes.app11Groups),
                  ),
                ),
                const SizedBox(height: GtSpace.s3),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HỘ CHIẾU CỦA TÔI',
                          style: GtTextStyles.overline.copyWith(color: on.withValues(alpha: 0.7)),
                        ),
                        Text(
                          d?.displayName ?? '',
                          style: GtTextStyles.displayLg.copyWith(color: on),
                        ),
                      ],
                    ),
                  ),
                  if (!fixed && d != null && season != null)
                    _SeasonPicker(cityId: d.cityId, current: season, seasons: d.seasons),
                ],
              ),
              if (d != null) ...[
                const SizedBox(height: GtSpace.s3),
                if (fixed)
                  Text(
                    [?city?.name, ?season?.name].join(' · '),
                    style: GtTextStyles.labelLg.copyWith(color: on),
                  )
                else
                  Wrap(
                    spacing: GtSpace.s2,
                    runSpacing: GtSpace.s2,
                    children: [
                      for (final city in d.cities)
                        _CityChip(
                          label: city.name,
                          selected: city.id == d.cityId,
                          onTap: () {
                            if (city.id == d.cityId) return;
                            ref.read(analyticsTrackerProvider).track('passport_city_switch', {
                              'cityId': city.id,
                            });
                            ref.read(passportSelectionProvider.notifier).showCity(city.id);
                          },
                        ),
                    ],
                  ),
                const SizedBox(height: GtSpace.s3),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(label: 'Tem', value: '${d.stampCount}'),
                    ),
                    const SizedBox(width: GtSpace.s2),
                    Expanded(
                      child: _Stat(
                        label: 'Tuần',
                        value: d.weekCount == 0
                            ? '–'
                            : '${d.currentWeekNo ?? d.weekCount}/${d.weekCount}',
                      ),
                    ),
                  ],
                ),
                // BR-09, STT 9: đủ số tem tối thiểu thì mở APP-25 với thành phố và mùa đang xem
                if (season != null && d.stampCount >= d.posterMinStamps) ...[
                  const SizedBox(height: GtSpace.s3),
                  // Bìa nền đậm theo bộ: chữ, viền và nền nhấn của nút dùng màu chữ trên bìa
                  Theme(
                    data: Theme.of(context).copyWith(
                      extensions: [
                        c.copyWith(textPrimary: on, surfaceSunken: on.withValues(alpha: 0.12)),
                        context.gtShadows,
                      ],
                    ),
                    child: GtButton.secondary(
                      label: 'Poster mùa của tôi',
                      icon: GtIconName.star,
                      compact: true,
                      onPressed: () => unawaited(
                        context.push(Routes.app25Poster(d.cityId, seasonId: season.id)),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SeasonPicker extends ConsumerWidget {
  const _SeasonPicker({required this.cityId, required this.current, required this.seasons});

  final int cityId;
  final PassportOption current;
  final List<PassportOption> seasons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return PopupMenuButton<int>(
      tooltip: 'Chọn mùa',
      color: c.surfaceCard,
      onSelected: (id) => ref.read(passportSelectionProvider.notifier).showSeason(cityId, id),
      itemBuilder: (_) => [
        for (final s in seasons) PopupMenuItem(value: s.id, child: Text(s.name)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: GtSize.touchMin),
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
        decoration: BoxDecoration(
          color: c.textOnInverse.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(GtRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.name, style: GtTextStyles.labelMd.copyWith(color: c.textOnInverse)),
            const SizedBox(width: GtSpace.s1),
            RotatedBox(
              quarterTurns: 1,
              child: GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textOnInverse),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.textOnInverse : c.textOnInverse.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s2),
            child: Text(
              label,
              style: GtTextStyles.labelMd.copyWith(
                color: selected ? c.surfaceInverse : c.textOnInverse,
              ),
            ),
          ),
        ),
      ),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3, vertical: GtSpace.s2),
        decoration: BoxDecoration(
          color: c.textOnInverse.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(GtRadius.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GtTextStyles.caption.copyWith(color: c.textOnInverse.withValues(alpha: 0.7)),
            ),
            Text(value, style: GtTextStyles.displaySm.copyWith(color: c.textOnInverse)),
          ],
        ),
      ),
    );
  }
}

/// STT 4: hàng tuần, mới nhất ở trên.
class _Weeks extends StatelessWidget {
  const _Weeks({required this.data});

  final PassportData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final week in data.weeks) ...[_WeekCard(week: week), const SizedBox(height: GtSpace.s3)],
    ],
  );
}

class _WeekCard extends ConsumerWidget {
  const _WeekCard({required this.week});

  final PassportWeek week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    // BR-05: tuần này có viền nổi bật và nhãn
    final current = week.status == PassportWeekStatus.current;
    final done = week.slots.where((s) => s.stamp != null).length;
    return Container(
      padding: const EdgeInsets.all(GtSpace.s3),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.md),
        border: Border.all(color: current ? c.action : c.borderDefault, width: current ? 2 : 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Tuần ${week.weekNo}',
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
              if (current)
                Text(' (tuần này)', style: GtTextStyles.labelMd.copyWith(color: c.actionText)),
              const Spacer(),
              Text('$done/3', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: GtSpace.s2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [for (final slot in week.slots) _Cell(week: week, slot: slot)],
          ),
        ],
      ),
    );
  }
}

/// STT 5: con tem hoặc ô trống / lỡ / chưa tới (BR-03).
class _Cell extends ConsumerWidget {
  const _Cell({required this.week, required this.slot});

  final PassportWeek week;
  final PassportSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final name = switch (slot.difficulty) {
      PassportDifficulty.easy => 'Dễ',
      PassportDifficulty.medium => 'Vừa',
      PassportDifficulty.hard => 'Khó',
    };
    final kind = passportCellOf(week.status, slot);
    final stamp = slot.stamp;
    final missionId = slot.missionId;
    final onTap = switch (kind) {
      // AC-01
      PassportCell.stamped => () {
        ref.read(analyticsTrackerProvider).track('stamp_tap', {'missionId': stamp!.missionId});
        unawaited(context.push(Routes.app23Stamp(stamp.missionId), extra: 'passport'));
      },
      // AC-04
      PassportCell.open when missionId != null => () => unawaited(
        context.push(Routes.app09Mission(missionId)),
      ),
      _ => null,
    };
    final mark = StampMark(
      difficulty: slot.difficulty,
      size: _stampSize,
      kind: kind,
      child: switch (kind) {
        PassportCell.stamped => null,
        PassportCell.missed => Text('Lỡ', style: GtTextStyles.caption.copyWith(color: c.textMuted)),
        PassportCell.open when missionId != null => GtIcon(GtIconName.plus, color: c.textMuted),
        _ => const SizedBox.shrink(),
      },
    );
    final label = switch (kind) {
      PassportCell.stamped => 'Tem $name',
      PassportCell.open => 'Ô $name còn trống',
      PassportCell.missed => 'Lỡ ô $name',
      PassportCell.upcoming => 'Ô $name chưa tới',
    };
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: kind == PassportCell.upcoming ? 0.4 : 1,
        child: InkResponse(onTap: onTap, radius: _stampSize / 2, child: mark),
      ),
    );
  }
}

/// STT 8, A3, A4: hộ chiếu trống.
class _Empty extends StatelessWidget {
  const _Empty({required this.data});

  final PassportData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final city = data.cities.where((o) => o.id == data.cityId).firstOrNull?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: GtSpace.s8),
        // 3 ô chờ đóng dấu, mỗi độ khó một hình và màu
        const ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              StampMark(
                difficulty: PassportDifficulty.easy,
                size: _emptyStampSize,
                kind: PassportCell.open,
              ),
              StampMark(
                difficulty: PassportDifficulty.medium,
                size: _emptyStampSize,
                kind: PassportCell.open,
              ),
              StampMark(
                difficulty: PassportDifficulty.hard,
                size: _emptyStampSize,
                kind: PassportCell.open,
              ),
            ],
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        Text(
          'Hộ chiếu $city đang trống',
          textAlign: TextAlign.center,
          style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Hoàn thành nhiệm vụ đầu tiên ở $city để nhận con tem đầu tiên.',
          textAlign: TextAlign.center,
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s6),
        GtButton(label: 'Xem nhiệm vụ tuần này', onPressed: () => context.go(Routes.app07Home)),
        if (!data.hasGroup) ...[
          const SizedBox(height: GtSpace.s3),
          Row(
            children: [
              Expanded(
                child: GtButton.secondary(
                  label: 'Tạo nhóm',
                  compact: true,
                  onPressed: () => unawaited(context.push(Routes.app12CreateGroup)),
                ),
              ),
              const SizedBox(width: GtSpace.s2),
              Expanded(
                child: GtButton.secondary(
                  label: 'Nhập mã nhóm',
                  compact: true,
                  onPressed: () => unawaited(context.push(Routes.app14Join)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
