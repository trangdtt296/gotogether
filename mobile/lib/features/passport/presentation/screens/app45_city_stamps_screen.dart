/// APP-45 Tem theo thành phố – docs/srs/APP-45.md
///
/// MVP (BR-04): chỉ 3 ô thường mỗi tuần, chưa có ô bí mật / tem hiếm.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app45_city_stamps_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

const double _stampSize = 84;

class App45CityStampsScreen extends ConsumerWidget {
  const App45CityStampsScreen({required this.cityId, super.key});

  final int cityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = app45CityStampsProvider(cityId);
    Future<void> reload() => ref.refresh(app45CityStampsProvider(cityId).future).then((_) {});
    // E1, E2: banner chung của APP-47, lưới để rỗng (QĐ-15, QĐ-16)
    ref
      ..listenErrorBanner(
        provider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
        onRetry: reload,
      )
      // Mục 11: stamp_city_view, chỉ ghi lúc mở (đổi mùa vẫn giữ dữ liệu cũ nên không ghi lại)
      ..listen(provider, (previous, next) {
        final data = next.value;
        if (previous?.value == null && data != null) {
          ref.read(analyticsTrackerProvider).track('stamp_city_view', {
            'cityId': data.cityId,
            'seasonId': data.seasonId,
          });
        }
      });
    final state = ref.watch(provider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: data == null ? 'Tem theo thành phố' : 'Tem ở ${data.cityName}',
        showBack: true,
        // AC-03
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.app26Collection),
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
        child: data == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(GtSpace.s5),
                children: [if (state.isLoading) const GtSkeletonList()],
              )
            : _Body(data: data, busy: state.isLoading),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.busy});

  final CityStampsData data;

  /// Đang tải mùa khác.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final empty = data.weeks.every((w) => w.slots.every((s) => s.missionId == null));
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
      // Phần đầu + lưới theo tuần (hoặc khối trống)
      itemCount: 1 + (empty ? 1 : data.weeks.length),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // STT 1
              Text(
                '${data.stampCount} tem · ${data.seasonCount} mùa đã tham gia',
                style: GtTextStyles.labelLg.copyWith(color: c.textSecondary),
              ),
              if (data.seasons.isNotEmpty) ...[
                const SizedBox(height: GtSpace.s3),
                _SeasonFilter(data: data),
              ],
              if (!empty) ...[
                const SizedBox(height: GtSpace.s3),
                Text(
                  'Ô có tem bấm được để xem chi tiết. '
                  'Ô mờ là nhiệm vụ nhóm bạn chưa làm trong tuần đó.',
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                ),
              ],
              const SizedBox(height: GtSpace.s4),
            ],
          );
        }
        return AnimatedOpacity(
          duration: GtDurations.micro,
          opacity: busy ? 0.5 : 1,
          child: empty
              ? _Empty(cityName: data.cityName)
              : Padding(
                  padding: const EdgeInsets.only(bottom: GtSpace.s3),
                  child: _WeekCard(week: data.weeks[index - 1], city: data.cityName),
                ),
        );
      },
    );
  }
}

/// STT 2: bộ lọc mùa.
class _SeasonFilter extends ConsumerWidget {
  const _SeasonFilter({required this.data});

  final CityStampsData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    // Đổi màu ngay khi bấm, không chờ tải xong
    final selected = ref.watch(citySeasonSelectionProvider(data.cityId)) ?? data.seasonId;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final season in data.seasons)
            Padding(
              padding: const EdgeInsets.only(right: GtSpace.s2),
              child: Semantics(
                button: true,
                selected: season.id == selected,
                child: Material(
                  color: season.id == selected ? c.surfaceInverse : c.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(GtRadius.sm),
                    side: season.id == selected
                        ? BorderSide.none
                        : BorderSide(color: c.borderDefault, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    // AC-01
                    onTap: () =>
                        ref.read(citySeasonSelectionProvider(data.cityId).notifier).show(season.id),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: GtSize.touchMin),
                      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
                      alignment: Alignment.center,
                      child: Text(
                        season.name,
                        style: GtTextStyles.labelMd.copyWith(
                          color: season.id == selected ? c.textOnInverse : c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// STT 3: một tuần gồm 3 ô (BR-03).
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week, required this.city});

  final CityStampWeek week;
  final String city;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.all(GtSpace.s3),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.md),
        border: Border.all(color: c.borderDefault, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Tuần ${week.weekNo}', style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
          const SizedBox(height: GtSpace.s2),
          Row(
            children: [
              for (final slot in week.slots)
                Expanded(
                  child: Center(
                    child: _Cell(slot: slot, city: city),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends ConsumerWidget {
  const _Cell({required this.slot, required this.city});

  final CityStampSlot slot;
  final String city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final name = switch (slot.difficulty) {
      PassportDifficulty.easy => 'Dễ',
      PassportDifficulty.medium => 'Vừa',
      PassportDifficulty.hard => 'Khó',
    };
    final missionId = slot.missionId;
    final stamped = missionId != null;
    return Semantics(
      button: stamped,
      label: stamped ? 'Tem $name' : 'Ô $name chưa có tem',
      excludeSemantics: true,
      child: InkResponse(
        // AC-02
        onTap: stamped
            ? () {
                ref.read(analyticsTrackerProvider).track('stamp_tap', {'missionId': missionId});
                unawaited(context.push(Routes.app23Stamp(missionId), extra: 'stamp_city'));
              }
            : null,
        radius: _stampSize / 2,
        child: StampMark(
          difficulty: slot.difficulty,
          size: _stampSize,
          kind: stamped ? PassportCell.stamped : PassportCell.open,
          city: city,
          icon: slot.icon,
          child: stamped
              ? null
              : Text('Chưa có', style: GtTextStyles.caption.copyWith(color: c.textMuted)),
        ),
      ),
    );
  }
}

/// STT 4, E3: mùa đang chọn chưa có tem.
class _Empty extends StatelessWidget {
  const _Empty({required this.cityName});

  final String cityName;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: GtSpace.s8),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final difficulty in PassportDifficulty.values)
                StampMark(difficulty: difficulty, size: _stampSize, kind: PassportCell.open),
            ],
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        Text(
          'Mùa này bạn chưa có tem nào ở $cityName.',
          textAlign: TextAlign.center,
          style: GtTextStyles.bodyLg.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: GtSpace.s6),
        GtButton(label: 'Xem nhiệm vụ tuần này', onPressed: () => context.go(Routes.app07Home)),
      ],
    );
  }
}
