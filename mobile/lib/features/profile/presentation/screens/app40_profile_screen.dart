/// APP-40 Hồ sơ cá nhân (tab "Hồ sơ") – docs/srs/APP-40.md
///
/// Phạm vi MVP (BR-04, QĐ-65, quyết định 04/12/2026): ẩn "Vé của tôi", "Chung kết mùa", "Premium",
/// khung avatar Premium và "Ví voucher". Mục chưa có màn hình đích (APP-26, APP-31) chưa
/// nối route, đánh dấu ở từng chỗ.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App40ProfileScreen extends ConsumerStatefulWidget {
  const App40ProfileScreen({super.key});

  @override
  ConsumerState<App40ProfileScreen> createState() => _App40ProfileScreenState();
}

class _App40ProfileScreenState extends ConsumerState<App40ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Mục 11: me_view khi mở APP-40
    ref.read(analyticsTrackerProvider).track('me_view');
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(meOverviewProvider);
    // E1, E2: banner chung MSG-47-01 / MSG-47-08; đóng banner thì 3 ô số hiện dấu gạch ngang
    ref.listenErrorBanner(
      meOverviewProvider.select((o) => o.hasError ? ErrorBanner.fromError(o.error!) : null),
      onRetry: () => ref.refresh(meOverviewProvider.future),
    );
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfacePage,
      appBar: GtAppBar(
        title: 'Hồ sơ',
        showBack: false,
        actions: [
          // STT 4: Cài đặt nằm ở góc trên, không nằm trong danh sách mục
          GtIconButton(
            icon: GtIconName.settings,
            tooltip: 'Cài đặt',
            onPressed: () => unawaited(context.push(Routes.app42Settings)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(meOverviewProvider.future).then((_) {}, onError: (_) {}),
        color: c.action,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s5, GtSpace.s5, GtSpace.s8),
          children: [
            // STT 1, 2: thông tin người dùng, nút Sửa
            _Header(data: overview.asData?.value, loading: overview.isLoading),
            const SizedBox(height: GtSpace.s4),
            // STT 3: 3 ô số; chưa có số liệu thì gạch ngang (MSG-40-02), đang tải thì khung xương
            _Stats(overview: overview),
            const SizedBox(height: GtSpace.s5),
            // STT 4: danh sách mục
            GtCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  GtListTile(
                    title: 'Bộ sưu tập của tôi',
                    subtitle: 'Tem, huy hiệu',
                    leading: _MenuIcon(
                      icon: GtIconName.collection,
                      color: c.actionText,
                      background: c.actionTint,
                    ),
                    // TODO(KAN-62): AC-02 mở APP-26 khi màn này có route.
                    onTap: () {},
                  ),
                  // Thụt tới mép chữ: lề 16 + ô icon 40 + khoảng cách 16
                  const GtListDivider(indent: 72),
                  GtListTile(
                    title: 'Đề xuất nhiệm vụ',
                    subtitle: 'Gửi ý tưởng nhiệm vụ mới',
                    leading: _MenuIcon(
                      icon: GtIconName.plus,
                      color: c.infoText,
                      background: c.infoTint,
                    ),
                    // TODO(KAN-69): AC-02 mở APP-31 khi màn này có route.
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.data, required this.loading});

  final MeOverview? data;
  final bool loading;

  /// "Hà Nội, tham gia từ 11/2026" (giờ Việt Nam); thiếu thành phố thì chỉ còn phần tham gia.
  static String subtitleOf(MeOverview d) {
    final vn = toVietnamTime(d.joinedAt);
    final month = '${vn.month.toString().padLeft(2, '0')}/${vn.year}';
    final city = d.cityName;
    return city == null || city.isEmpty ? 'Tham gia từ $month' : '$city, tham gia từ $month';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final d = data;
    return GtCard(
      child: Row(
        children: [
          GtAvatar(size: 72, url: d?.avatarUrl, name: d?.displayName),
          const SizedBox(width: GtSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (d != null) ...[
                  Text(
                    d.displayName ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
                  ),
                  Text(subtitleOf(d), style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                ] else if (loading) ...const [
                  GtSkeleton.text(width: 120, height: 22),
                  SizedBox(height: GtSpace.s2),
                  GtSkeleton.text(width: 160),
                ],
              ],
            ),
          ),
          const SizedBox(width: GtSpace.s2),
          // AC-01: mở APP-41
          GtIconButton(
            icon: GtIconName.edit,
            tooltip: 'Sửa hồ sơ',
            onPressed: () => unawaited(context.push(Routes.app41EditProfile)),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.overview});

  final AsyncValue<MeOverview> overview;

  @override
  Widget build(BuildContext context) {
    final d = overview.asData?.value;
    final loading = overview.isLoading && d == null;
    String text(int? v) => v == null ? '–' : '$v';
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: GtIconName.passport,
            iconColor: context.gt.brandCoral,
            label: 'Tem',
            value: text(d?.stampCount),
            loading: loading,
          ),
        ),
        const SizedBox(width: GtSpace.s3),
        Expanded(
          child: _StatTile(
            icon: GtIconName.group,
            iconColor: context.gt.info,
            label: 'Nhóm',
            value: text(d?.groupCount),
            loading: loading,
          ),
        ),
        const SizedBox(width: GtSpace.s3),
        Expanded(
          child: _StatTile(
            icon: GtIconName.star,
            iconColor: context.gt.warning,
            label: 'Huy hiệu',
            value: text(d?.badgeCount),
            loading: loading,
          ),
        ),
      ],
    );
  }
}

/// Icon của một mục: ô vuông bo góc nền nhạt, cùng cỡ với khung bên trái của GtListTile.
class _MenuIcon extends StatelessWidget {
  const _MenuIcon({required this.icon, required this.color, required this.background});

  final GtIconName icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: GtSize.avatar,
      height: GtSize.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: GtIcon(icon, size: GtSize.iconSm, color: color),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.loading,
  });

  final GtIconName icon;
  final Color iconColor;

  final String label;
  final String value;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      label: '$label: ${loading ? 'đang tải' : value}',
      excludeSemantics: true,
      child: GtCard(
        padding: const EdgeInsets.symmetric(vertical: GtSpace.s4, horizontal: GtSpace.s2),
        child: Column(
          children: [
            GtIcon(icon, color: iconColor),
            const SizedBox(height: GtSpace.s2),
            if (loading)
              const GtSkeleton.text(width: 32, height: 28)
            else
              Text(value, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
            Text(label, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}
