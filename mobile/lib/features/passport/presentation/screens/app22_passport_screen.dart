/// APP-22 Hộ chiếu của tôi – docs/srs/APP-22.md
///
/// MVP (BR-10): chỉ 3 ô thường mỗi tuần; cột tem hiếm làm sau cùng Premium. Nút "Poster mùa của
/// tôi" (BR-09) hiện khi đủ số tem tối thiểu (APP-25 BR-01).
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app22_passport_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

const double _stampSize = 84;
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

    final scaffold = Scaffold(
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
    // Bìa nền đậm: giờ, sóng, pin phải ngược màu với phần còn lại của app. Dải nền giữ cố định để
    // nội dung kéo lên không đè vào.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: GtPageBackground.overlayStyleFor(
        ThemeData.estimateBrightnessForColor(c.surfaceInverse),
      ),
      child: Stack(
        children: [
          scaffold,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top,
            child: ColoredBox(
              key: const ValueKey('passport-status-strip'),
              color: c.surfaceInverse,
            ),
          ),
        ],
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
              Text(
                'HỘ CHIẾU CỦA TÔI',
                style: GtTextStyles.overline.copyWith(color: on.withValues(alpha: 0.7)),
              ),
              Text(d?.displayName ?? '', style: GtTextStyles.displayLg.copyWith(color: on)),
              if (d != null) ...[
                const SizedBox(height: GtSpace.s3),
                if (fixed)
                  Text(
                    [?city?.name, ?season?.name].join(' · '),
                    style: GtTextStyles.labelLg.copyWith(color: on),
                  )
                else
                  _Filters(data: d),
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

/// STT 1, 2: chọn thành phố, mùa; cùng kiểu với APP-27.
class _Filters extends ConsumerWidget {
  const _Filters({required this.data});

  final PassportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.read(passportSelectionProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: GtDropdown(
            tooltip: 'Chọn thành phố',
            selected: data.cityId,
            options: [for (final o in data.cities) (id: o.id, name: o.name)],
            onSelected: (id) {
              if (id == data.cityId) return;
              ref.read(analyticsTrackerProvider).track('passport_city_switch', {'cityId': id});
              selection.showCity(id);
            },
          ),
        ),
        if (data.seasons.isNotEmpty) ...[
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: GtDropdown(
              tooltip: 'Chọn mùa',
              selected: data.seasonId,
              options: [for (final o in data.seasons) (id: o.id, name: o.name)],
              onSelected: (id) => selection.showSeason(data.cityId, id),
            ),
          ),
        ],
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

/// STT 4: hàng tuần. Tuần này trên cùng, rồi các tuần đã qua, tuần chưa tới ở cuối.
class _Weeks extends StatelessWidget {
  const _Weeks({required this.data});

  final PassportData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final order = passportWeekOrder(data.weeks);
    final city = data.cities.where((o) => o.id == data.cityId).firstOrNull?.name ?? '';
    List<Widget> cards(List<PassportWeek> weeks) => [
      for (final week in weeks) ...[
        _WeekCard(week: week, city: city),
        const SizedBox(height: GtSpace.s3),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...cards(order.now),
        if (order.upcoming.isNotEmpty) ...[
          const SizedBox(height: GtSpace.s2),
          Semantics(
            header: true,
            child: Text('Sắp tới', style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
          ),
          const SizedBox(height: GtSpace.s3),
          ...cards(order.upcoming),
        ],
      ],
    );
  }
}

class _WeekCard extends ConsumerWidget {
  const _WeekCard({required this.week, required this.city});

  final PassportWeek week;
  final String city;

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
              Expanded(
                child: Wrap(
                  children: [
                    Text(
                      'Tuần ${week.weekNo}',
                      style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                    ),
                    if (current)
                      Text(
                        ' (tuần này)',
                        style: GtTextStyles.labelMd.copyWith(color: c.actionText),
                      ),
                  ],
                ),
              ),
              Text('$done/3', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: GtSpace.s2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final slot in week.slots)
                Expanded(
                  child: _Cell(week: week, slot: slot, city: city),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// STT 5: con tem hoặc ô trống / chưa hoàn thành / chưa tới (BR-03).
class _Cell extends ConsumerWidget {
  const _Cell({required this.week, required this.slot, required this.city});

  final PassportWeek week;
  final PassportSlot slot;
  final String city;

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
    final title = stamp?.missionTitle;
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
      city: city,
      icon: stamp?.icon,
      caption: stamp == null ? null : stampDateLabel(stamp.awardedAt),
      child: switch (kind) {
        PassportCell.stamped => null,
        PassportCell.missed => _SlotHint(name: name),
        PassportCell.upcoming => _SlotHint(name: name, icon: GtIconName.lock),
        PassportCell.open => _SlotHint(
          name: name,
          icon: missionId == null ? null : GtIconName.plus,
        ),
      },
    );
    // STT 5: chữ dưới ô là tên nhiệm vụ của con tem, hoặc nói rõ ô đã qua mà chưa làm
    final note = kind == PassportCell.missed ? 'Chưa hoàn thành' : title;
    final label = switch (kind) {
      PassportCell.stamped => title == null ? 'Tem $name' : 'Tem $name, nhiệm vụ $title',
      PassportCell.open => 'Ô $name còn trống',
      PassportCell.missed => 'Ô $name chưa hoàn thành',
      PassportCell.upcoming => 'Ô $name chưa tới',
    };
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GtRadius.md),
        child: Column(
          children: [
            mark,
            // Tên quá 3 dòng đọc đủ ở APP-23
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s1, GtSpace.s1, GtSpace.s1, 0),
                child: Text(
                  note,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GtTextStyles.caption.copyWith(
                    color: title == null ? c.textSecondary : c.textPrimary,
                    fontWeight: title == null ? null : FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Trong ô chưa có tem: độ khó, kèm ổ khóa (tuần chưa tới) hoặc dấu cộng (còn làm được).
class _SlotHint extends StatelessWidget {
  const _SlotHint({required this.name, this.icon});

  final String name;
  final GtIconName? icon;

  @override
  Widget build(BuildContext context) {
    final color = context.gt.textMuted;
    return Padding(
      padding: const EdgeInsets.all(GtSpace.s4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) GtIcon(icon, size: GtSize.iconSm, color: color),
            Text(name, style: GtTextStyles.labelMd.copyWith(color: color)),
          ],
        ),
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
          GtButtonPair(
            first: GtButton.secondary(
              label: 'Tạo nhóm',
              compact: true,
              onPressed: () => unawaited(context.push(Routes.app12CreateGroup)),
            ),
            second: GtButton.secondary(
              label: 'Nhập mã nhóm',
              compact: true,
              onPressed: () => unawaited(context.push(Routes.app14Join)),
            ),
          ),
        ],
      ],
    );
  }
}
