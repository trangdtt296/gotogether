/// APP-26 Bộ sưu tập của tôi – docs/srs/APP-26.md
///
/// STT 5 (nút "Poster mùa của tôi"): hiện khi có thành phố đủ tem để mở poster; một thành phố thì mở
/// thẳng APP-25, nhiều thành phố thì chọn trước (GT-043). Huy hiệu "Săn tem hiếm" chỉ hiện khi quản
/// trị bật (tem hiếm phát triển sau, QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app26_collection_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_picture.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Biểu tượng huy hiệu theo mã; mã lạ (admin thêm sau) dùng ngôi sao.
GtIconName _badgeIcon(String code) => switch (code) {
  'FIRST_TRIP' => GtIconName.flash,
  'PATHFINDER' => GtIconName.directions,
  'BACKPACKER' => GtIconName.passport,
  'RARE_HUNTER' => GtIconName.star,
  'FOUR_WEEK_STREAK' => GtIconName.calendar,
  'THREE_CITIES' => GtIconName.pin,
  'HARD_GOER' => GtIconName.lock,
  'FULL_SEASON' => GtIconName.check,
  _ => GtIconName.star,
};

class App26CollectionScreen extends ConsumerWidget {
  const App26CollectionScreen({super.key});

  // AC-03: về APP-40
  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(Routes.app40Profile);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(app26CollectionProvider);
    final overview = ref.watch(meOverviewProvider);
    ref.listenErrorBanner(
      app26CollectionProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(app26CollectionProvider.future),
    );
    final c = context.gt;
    final data = collection.hasError ? null : collection.value;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(title: 'Bộ sưu tập của tôi', showBack: true, onBack: () => _back(context)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(app26CollectionProvider.future).then((_) {}, onError: (_) {}),
        color: c.action,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s4, GtSpace.s5, GtSpace.s8),
          children: [
            // STT 1
            _Header(
              name: overview.asData?.value.displayName,
              avatarUrl: overview.asData?.value.avatarUrl,
              groupCount: overview.asData?.value.groupCount,
            ),
            const SizedBox(height: GtSpace.s4),
            if (data == null && collection.isLoading)
              const _LoadingBody()
            else if (data != null) ...[
              // STT 2
              _Stats(data: data),
              // STT 5
              if (data.posterCities.isNotEmpty) ...[
                const SizedBox(height: GtSpace.s3),
                GtButton.secondary(
                  label: 'Poster mùa của tôi',
                  icon: GtIconName.star,
                  onPressed: () => unawaited(_openPoster(context, ref, data.posterCities)),
                ),
              ],
              const SizedBox(height: GtSpace.s6),
              // STT 3
              Text(
                'Tem theo thành phố',
                style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: GtSpace.s3),
              _Cities(
                cities: data.cities,
                // AC-01
                onOpen: (city) => unawaited(context.push(Routes.app45CityStamps(city.cityId))),
              ),
              const SizedBox(height: GtSpace.s6),
              // STT 4
              Text('Huy hiệu', style: GtTextStyles.displaySm.copyWith(color: c.textPrimary)),
              const SizedBox(height: GtSpace.s3),
              _Badges(
                badges: data.badges,
                // AC-02, A1
                onOpen: (badge) => unawaited(_showBadge(context, badge)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// STT 5: một thành phố đủ điều kiện thì mở thẳng APP-25, nhiều thì chọn thành phố trước
Future<void> _openPoster(
  BuildContext context,
  WidgetRef ref,
  List<CollectionPosterCity> cities,
) async {
  ref.read(analyticsTrackerProvider).track('collection_poster_tap', {'cityCount': cities.length});
  var chosen = cities.first;
  if (cities.length > 1) {
    final picked = await showGtBottomSheet<CollectionPosterCity>(
      context,
      title: 'Chọn thành phố',
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final city in cities)
            Padding(
              padding: const EdgeInsets.only(bottom: GtSpace.s2),
              child: GtButton.secondary(
                label: city.name,
                onPressed: () => Navigator.of(sheet).pop(city),
              ),
            ),
          const SizedBox(height: GtSpace.s2),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    chosen = picked;
  }
  if (!context.mounted) return;
  await context.push(Routes.app25Poster(chosen.cityId, seasonId: chosen.seasonId));
}

// A1: tên, điều kiện đạt, ngày đạt (hoặc tiến độ nếu chưa đạt)
Future<void> _showBadge(BuildContext context, CollectionBadge badge) {
  return showGtBottomSheet<void>(
    context,
    title: badge.name,
    builder: (sheet) {
      final c = sheet.gt;
      final status = badge.earned
          ? 'Đạt ngày ${formatDayMonthYear(toVietnamTime(badge.awardedAt!))}'
          : 'Tiến độ ${badge.progress}/${badge.target}';
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _BadgeIcon(badge: badge, size: 72)),
          const SizedBox(height: GtSpace.s4),
          Text(badge.description, style: GtTextStyles.bodyLg.copyWith(color: c.textPrimary)),
          const SizedBox(height: GtSpace.s2),
          Text(
            status,
            style: GtTextStyles.labelMd.copyWith(
              color: badge.earned ? c.successText : c.textSecondary,
            ),
          ),
          const SizedBox(height: GtSpace.s4),
        ],
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.avatarUrl, required this.groupCount});

  final String? name;
  final String? avatarUrl;
  final int? groupCount;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Row(
      children: [
        GtAvatar(size: 56, url: avatarUrl, name: name),
        const SizedBox(width: GtSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (name == null)
                const GtSkeleton.text(width: 140, height: 20)
              else
                Text(
                  name!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
                ),
              if (groupCount != null)
                Text(
                  'Thành viên của $groupCount nhóm',
                  style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.data});

  final CollectionData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final tiles = [
      ('Tem', data.stampCount, c.textPrimary),
      ('Thành phố', data.cityCount, c.textPrimary),
      ('Đề xuất duyệt', data.approvedProposalCount, c.textPrimary),
    ];
    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: GtSpace.s2),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3, vertical: GtSpace.s3),
              decoration: BoxDecoration(
                color: c.surfaceCard,
                borderRadius: BorderRadius.circular(GtRadius.md),
                border: Border.all(color: c.borderHairline, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${tiles[i].$2}',
                    style: GtTextStyles.displaySm.copyWith(color: tiles[i].$3),
                  ),
                  Text(
                    tiles[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GtTextStyles.bodySm.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Cities extends StatelessWidget {
  const _Cities({required this.cities, required this.onOpen});

  final List<CollectionCity> cities;
  final ValueChanged<CollectionCity> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    if (cities.isEmpty) {
      return GtCard(
        child: Text(
          'Hoàn thành nhiệm vụ cùng nhóm để nhận tem đầu tiên.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
      );
    }
    return GtCard(
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
      child: Column(
        children: [
          for (var i = 0; i < cities.length; i++) ...[
            if (i > 0) Divider(height: 1.5, thickness: 1.5, color: c.borderHairline),
            _CityRow(city: cities[i], onTap: cities[i].stampCount > 0 ? onOpen : null),
          ],
        ],
      ),
    );
  }
}

class _CityRow extends StatelessWidget {
  const _CityRow({required this.city, required this.onTap});

  final CollectionCity city;
  final ValueChanged<CollectionCity>? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    // BR-04: độ dài thanh theo thành phố nhiều tem nhất
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(GtRadius.pill),
      child: SizedBox(
        width: 110,
        height: 8,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.surfaceSunken)),
            FractionallySizedBox(
              widthFactor: (city.percent / 100).clamp(0, 1),
              child: ColoredBox(color: c.action),
            ),
          ],
        ),
      ),
    );
    return InkWell(
      onTap: onTap == null ? null : () => onTap!(city),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Expanded(
              child: Text(
                city.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
            ),
            bar,
            SizedBox(
              width: 44,
              child: Text(
                '${city.stampCount}',
                textAlign: TextAlign.right,
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.badges, required this.onOpen});

  final List<CollectionBadge> badges;
  final ValueChanged<CollectionBadge> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Wrap(
      spacing: GtSpace.s3,
      runSpacing: GtSpace.s3,
      children: [
        for (final b in badges)
          SizedBox(
            width: 72,
            child: InkWell(
              borderRadius: BorderRadius.circular(GtRadius.md),
              onTap: () => onOpen(b),
              child: Opacity(
                // Chưa đạt hiện mờ
                opacity: b.earned ? 1 : 0.4,
                child: Column(
                  children: [
                    _BadgeIcon(badge: b, size: 60),
                    const SizedBox(height: GtSpace.s1),
                    Text(
                      b.name,
                      textAlign: TextAlign.center,
                      style: GtTextStyles.bodySm.copyWith(
                        color: c.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.badge, required this.size});

  final CollectionBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final earned = badge.earned;
    final ink = earned ? c.premiumText : c.textMuted;
    return Semantics(
      label: '${badge.name}, ${earned ? 'đã đạt' : 'chưa đạt'}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: earned ? c.premiumTint : c.surfaceSunken,
          border: Border.all(color: earned ? c.accent : c.borderDefault, width: 2.5),
        ),
        alignment: Alignment.center,
        // ADM-20 BR-09: hình admin chọn, không có hoặc tải lỗi thì biểu tượng theo mã
        child: StampPicture(
          icon: badge.icon,
          size: size * 0.56,
          color: ink,
          fallback: GtIcon(_badgeIcon(badge.code), size: size * 0.46, color: ink),
        ),
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        GtSkeleton(height: 64, radius: GtRadius.md),
        SizedBox(height: GtSpace.s6),
        GtSkeleton(height: 156, radius: GtRadius.md),
        SizedBox(height: GtSpace.s6),
        GtSkeleton(height: 160, radius: GtRadius.md),
      ],
    );
  }
}
