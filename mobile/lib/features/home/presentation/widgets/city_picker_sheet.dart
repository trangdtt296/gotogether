/// APP-08 Chọn thành phố (bảng trượt trên APP-07) – docs/srs/APP-08.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app08_city_picker_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Thành phố người dùng bấm. `fromLocation`: bấm ô "Bạn đang ở" (AC-02).
typedef CityPick = ({int id, bool fromLocation});

/// AC-04: vuốt xuống, bấm ra ngoài hoặc Back thì trả `null`, giữ thành phố cũ.
///
/// [knownNearby]: thành phố đang đứng đã biết từ Trang chủ, dùng khi mất mạng (E2).
Future<CityPick?> showCityPickerSheet(
  BuildContext context, {
  required int currentCityId,
  HomeCity? knownNearby,
}) {
  return showGtBottomSheet<CityPick>(
    context,
    title: 'Chọn thành phố',
    builder: (context) => _CityPicker(currentCityId: currentCityId, knownNearby: knownNearby),
  );
}

class _CityPicker extends ConsumerStatefulWidget {
  const _CityPicker({required this.currentCityId, required this.knownNearby});

  final int currentCityId;
  final HomeCity? knownNearby;

  @override
  ConsumerState<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends ConsumerState<_CityPicker> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A2: quay lại từ Cài đặt thì đọc lại quyền và vị trí
    _lifecycle = AppLifecycleListener(onShow: () => ref.invalidate(app08LocationProvider));
    unawaited(_trackView());
  }

  Future<void> _trackView() async {
    final tracker = ref.read(analyticsTrackerProvider);
    final permission = await ref.read(appPermissionsProvider).read(AppPermission.location);
    tracker.track('city_sheet_view', {
      'hasLocationPermission':
          permission == AppPermissionState.granted || permission == AppPermissionState.approximate,
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // AC-03: chưa hỏi thì xin quyền; đã từ chối thì mở Cài đặt
  Future<void> _enableLocation({required bool blocked}) async {
    final permissions = ref.read(appPermissionsProvider);
    if (blocked) {
      await permissions.openSettings();
    } else {
      await permissions.request(AppPermission.location);
    }
    if (mounted) ref.invalidate(app08LocationProvider);
  }

  void _pick(int cityId, {bool fromLocation = false}) =>
      Navigator.of(context).pop<CityPick>((id: cityId, fromLocation: fromLocation));

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final list = ref.watch(app08CitiesProvider());
    final cities = list.hasError ? null : list.value;
    final note = GtTextStyles.bodySm.copyWith(color: c.textSecondary);

    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, 0, GtSpace.s4, GtSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Xem nhiệm vụ tuần này của thành phố khác, ví dụ khi đi du lịch.', style: note),
          const SizedBox(height: GtSpace.s3),
          _locationBox(cities),
          // E2: mất mạng thì danh sách để rỗng, bấm "Thử lại" để tải lại
          if (list.hasError && !list.isLoading)
            _errorBanner(list.error!)
          else if (cities == null)
            const GtSkeletonList()
          else
            for (final city in cities.cities)
              _CityRow(
                city: city,
                selected: city.id == widget.currentCityId,
                onTap: () => _pick(city.id),
              ),
          const SizedBox(height: GtSpace.s3),
          Text(
            'Khi check-in, app kiểm tra bạn có đang ở đúng thành phố của nhiệm vụ không.',
            style: note,
          ),
        ],
      ),
    );
  }

  Widget _errorBanner(Object error) {
    final msg = ErrorBanner.fromError(error).msg;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      onRetry: () => ref.invalidate(app08CitiesProvider),
    );
  }

  /// STT 2 / STT 5: ô "Bạn đang ở", hoặc gợi ý bật vị trí.
  Widget _locationBox(HomeCityList? cities) {
    final Widget? box;
    switch (ref.watch(app08LocationProvider).value) {
      case LocationNotAllowed(:final blocked):
        box = GtBanner(
          message: msgBody(MsgCode.MSG_08_01),
          actionLabel: msgInfo(MsgCode.MSG_08_01).buttons,
          onAction: () => unawaited(_enableLocation(blocked: blocked)),
        );
      case LocationFound(:final latitude, :final longitude):
        box = _nearbyBox(ref.watch(app08CitiesProvider(latitude: latitude, longitude: longitude)));
      // Đang lấy vị trí, hoặc E1: ẩn ô
      case LocationUnavailable() || null:
        box = null;
    }
    if (box == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: GtSpace.s2),
      child: box,
    );
  }

  Widget? _nearbyBox(AsyncValue<HomeCityList> located) {
    if (located.isLoading) return null;
    final data = located.hasError ? null : located.value;
    // E2: mất mạng vẫn dùng được thành phố đã biết
    if (data == null) {
      final known = widget.knownNearby;
      return known == null ? null : _HereBox(name: known.name, onTap: () => _here(known.id));
    }
    // V-02: ở ngoài các thành phố đang hỗ trợ (A3)
    final nearby = data.cities.where((city) => city.id == data.nearbyCityId).firstOrNull;
    return nearby == null
        ? GtBanner(message: msgBody(MsgCode.MSG_08_02))
        : _HereBox(name: nearby.name, onTap: () => _here(nearby.id));
  }

  void _here(int cityId) => _pick(cityId, fromLocation: true);
}

class _HereBox extends StatelessWidget {
  const _HereBox({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final style = GtTextStyles.bodyMd.copyWith(color: c.textPrimary);
    return Material(
      color: c.successTint,
      borderRadius: BorderRadius.circular(GtRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: GtSize.touchMin),
          padding: const EdgeInsets.all(GtSpace.s3),
          child: Row(
            children: [
              GtIcon(GtIconName.pin, size: GtSize.iconSm, color: c.successText),
              const SizedBox(width: GtSpace.s2),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Bạn đang ở ',
                    children: [
                      TextSpan(
                        text: name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  style: style,
                ),
              ),
              GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Một thành phố: tên, số nhiệm vụ tuần này (BR-04), dấu chọn ở thành phố đang xem.
class _CityRow extends StatelessWidget {
  const _CityRow({required this.city, required this.selected, required this.onTap});

  final HomeCityOption city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final subtitle = switch (city.missionCount) {
      null => 'Chưa mở mùa',
      final count => '$count nhiệm vụ tuần này',
    };
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: GtSpace.s2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.borderHairline)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(city.name, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
                    Text(subtitle, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (selected)
                GtIcon(GtIconName.check, color: c.successText)
              else
                Container(
                  width: GtSize.iconSm,
                  height: GtSize.iconSm,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.borderDefault, width: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
