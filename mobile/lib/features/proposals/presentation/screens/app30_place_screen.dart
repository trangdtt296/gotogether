/// APP-30 Chọn địa điểm – docs/srs/APP-30.md
///
/// Trả [PlaceChoice] về màn hình gọi (APP-29).
library;

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/location/current_location.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/presentation/controllers/app30_place_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

const double _cityZoom = 13;
const double _pinZoom = 17;
const double _pinSize = 44;

class App30PlaceScreen extends ConsumerStatefulWidget {
  const App30PlaceScreen({required this.cityId, super.key, this.initial});

  final int cityId;
  final PlaceChoice? initial;

  @override
  ConsumerState<App30PlaceScreen> createState() => _App30PlaceScreenState();
}

class _App30PlaceScreenState extends ConsumerState<App30PlaceScreen> {
  final _map = MapController();
  final _query = TextEditingController();

  App30Place get _controller => ref.read(app30PlaceProvider(widget.cityId).notifier);

  @override
  void dispose() {
    _map.dispose();
    _query.dispose();
    super.dispose();
  }

  void _moveTo(({double latitude, double longitude}) point) =>
      _map.move(LatLng(point.latitude, point.longitude), _pinZoom);

  // Luồng chính bước 1: mở ở lựa chọn cũ, vị trí hiện tại nếu đang ở thành phố đó, hoặc thành phố
  Future<void> _onMapReady(LatLng center) async {
    final initial = widget.initial;
    if (initial != null) _controller.restore(initial);
    if (initial is PinnedPlaceChoice) return;
    _controller.movePin(center.latitude, center.longitude);
    final here = await ref.read(currentLocationProvider).readPrecise();
    if (!mounted || here == null) return;
    // Người dùng đã kéo hoặc tìm trong lúc chờ thì không giật bản đồ đi
    final point = ref.read(app30PlaceProvider(widget.cityId)).point;
    if (point == null || point.latitude != center.latitude) return;
    final area = ref.read(app30AreaProvider(widget.cityId)).value;
    if (area != null && !_inBounds(area, here)) return;
    _moveTo(here);
    _controller.movePin(here.latitude, here.longitude);
  }

  static bool _inBounds(PlaceArea a, ({double latitude, double longitude}) p) {
    final (minLat, minLng, maxLat, maxLng) = (a.minLat, a.minLng, a.maxLat, a.maxLng);
    if (minLat == null || minLng == null || maxLat == null || maxLng == null) return false;
    return p.latitude >= minLat &&
        p.latitude <= maxLat &&
        p.longitude >= minLng &&
        p.longitude <= maxLng;
  }

  // A2: cần quyền vị trí
  Future<void> _locate() async {
    final permissions = ref.read(appPermissionsProvider);
    var status = await permissions.read(AppPermission.location);
    if (status == AppPermissionState.notAsked) {
      status = await permissions.request(AppPermission.location);
    }
    if (status == AppPermissionState.denied) {
      await _askSettings();
      return;
    }
    final here = await ref.read(currentLocationProvider).readPrecise();
    if (!mounted || here == null) return;
    _moveTo(here);
    _controller.movePin(here.latitude, here.longitude);
  }

  // MSG-30-02: hỏi trước khi rời app sang Cài đặt
  Future<void> _askSettings() async {
    if (!mounted) return;
    final msg = msgInfo(MsgCode.MSG_30_02);
    final labels = msg.buttons.split(' / ');
    final open = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: labels.last,
      cancelLabel: labels.first,
      icon: GtIconName.pin,
    );
    if (open ?? false) await ref.read(appPermissionsProvider).openSettings();
  }

  // AC-02
  Future<void> _select(Place place) async {
    FocusScope.of(context).unfocus();
    _query.text = place.name;
    final point = await _controller.select(place);
    if (mounted && point != null) _moveTo(point);
  }

  // AC-03
  void _confirm() {
    final choice = _controller.confirm();
    if (choice != null) context.pop(choice);
  }

  @override
  Widget build(BuildContext context) {
    final provider = app30PlaceProvider(widget.cityId);
    final areaProvider = app30AreaProvider(widget.cityId);
    // E2, E3
    ref
      ..listenErrorBanner(provider.select((s) => s.banner), onRetry: () => _controller.retry())
      ..listenErrorBanner(
        areaProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
        onRetry: () => ref.refresh(areaProvider.future).then((_) {}),
      );
    final state = ref.watch(provider);
    final area = ref.watch(areaProvider);
    final data = area.hasError ? null : area.value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: const GtAppBar(title: 'Chọn địa điểm', showBack: true),
      body: Column(
        children: [
          Expanded(
            child: data == null
                // QĐ-15: lỗi thì nội dung để rỗng
                ? (area.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : const SizedBox.expand())
                : _buildMap(context, data, state),
          ),
          _Panel(
            cityName: data?.cityName,
            state: state,
            onFree: (value) => _controller.setFree(value: value),
            onConfirm: _confirm,
          ),
        ],
      ),
    );
  }

  Widget _buildMap(BuildContext context, PlaceArea area, App30State state) {
    final c = context.gt;
    final (minLat, minLng, maxLat, maxLng) = (area.minLat, area.minLng, area.maxLat, area.maxLng);
    final initial = widget.initial;
    final LatLng center;
    if (initial is PinnedPlaceChoice) {
      center = LatLng(initial.latitude, initial.longitude);
    } else if (area.centerLat != null && area.centerLng != null) {
      center = LatLng(area.centerLat!, area.centerLng!);
    } else if (minLat != null && minLng != null && maxLat != null && maxLng != null) {
      center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    } else {
      // Thành phố chưa gán ranh giới: hiện cả nước
      center = const LatLng(16.05, 108.2);
    }
    final results = state.results;
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: center,
            initialZoom: initial is PinnedPlaceChoice ? _pinZoom : _cityZoom,
            backgroundColor: c.surfaceSunken,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: () => unawaited(_onMapReady(center)),
            onPositionChanged: (camera, hasGesture) {
              if (!hasGesture) return;
              FocusScope.of(context).unfocus();
              _controller.movePin(camera.center.latitude, camera.center.longitude);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: ref.watch(appEnvProvider).mapTileUrl,
              userAgentPackageName: 'vn.gotogether.gotogether',
            ),
          ],
        ),
        // STT 2: ghim cố định giữa màn hình, mũi ghim đúng tâm bản đồ
        if (!state.free)
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: _pinSize),
                child: GtIcon(GtIconName.pin, size: _pinSize, color: context.gtMapPin),
              ),
            ),
          ),
        Positioned(
          right: GtSpace.s1,
          bottom: GtSpace.s1,
          child: Text(
            '© OpenStreetMap',
            style: GtTextStyles.caption.copyWith(color: c.textPrimary),
          ),
        ),
        // STT 3
        Positioned(
          right: GtSpace.s4,
          bottom: GtSpace.s8,
          child: Material(
            color: c.surfaceCard,
            shape: const CircleBorder(),
            elevation: 2,
            child: GtIconButton(
              icon: GtIconName.locate,
              tooltip: 'Vị trí hiện tại',
              onPressed: () => unawaited(_locate()),
            ),
          ),
        ),
        // STT 1
        Positioned(
          left: GtSpace.s4,
          right: GtSpace.s4,
          top: GtSpace.s3,
          bottom: GtSpace.s3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: c.surfaceCard,
                elevation: 2,
                borderRadius: BorderRadius.circular(GtRadius.lg),
                child: TextField(
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onChanged: _controller.search,
                  style: GtTextStyles.bodyLg.copyWith(color: c.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Tìm quán, địa danh, địa chỉ',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(GtSpace.s3),
                      child: GtIcon(GtIconName.search, size: GtSize.iconSm),
                    ),
                  ),
                ),
              ),
              if (results != null) ...[
                const SizedBox(height: GtSpace.s2),
                Flexible(
                  child: Material(
                    color: c.surfaceCard,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(GtRadius.md),
                    clipBehavior: Clip.antiAlias,
                    child: results.isEmpty
                        // E4
                        ? Padding(
                            padding: const EdgeInsets.all(GtSpace.s4),
                            child: Text(
                              'Không tìm thấy địa điểm phù hợp ở ${area.cityName}. '
                              'Bạn kéo bản đồ để ghim nhé.',
                              style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: results.length,
                            separatorBuilder: (_, _) => const GtListDivider(indent: GtSpace.s4),
                            itemBuilder: (_, i) => ListTile(
                              title: Text(results[i].name),
                              subtitle: Text(
                                results[i].address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => unawaited(_select(results[i])),
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Khung dưới: thông tin điểm ghim (STT 4), công tắc tự do (STT 5), nút xác nhận (STT 6).
class _Panel extends StatelessWidget {
  const _Panel({
    required this.cityName,
    required this.state,
    required this.onFree,
    required this.onConfirm,
  });

  final String? cityName;
  final App30State state;
  final ValueChanged<bool> onFree;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final pin = state.pin;
    final outside = pin != null && !pin.insideCity;
    final canConfirm = state.free || (pin != null && pin.insideCity);
    return Material(
      color: c.surfaceCard,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s4, GtSpace.s5, GtSpace.s3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!state.free && cityName != null) ...[
                if (outside)
                  // E1, V-01
                  Text(
                    fillMsgParams(msgBody(MsgCode.MSG_30_01), {'thành phố': cityName}),
                    style: GtTextStyles.bodyMd.copyWith(color: c.dangerText),
                  )
                else ...[
                  Text('Ghim đang ở', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
                  if (pin == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: GtSpace.s1),
                      // Đang lỗi thì để trống (QĐ-15)
                      child: state.banner == null
                          ? const LinearProgressIndicator()
                          : const SizedBox.shrink(),
                    )
                  else
                    Text(
                      [pin.name ?? 'Điểm đã ghim', ?pin.address].join(', '),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                    ),
                ],
                const SizedBox(height: GtSpace.s2),
              ],
              // A1
              SwitchListTile.adaptive(
                value: state.free,
                onChanged: onFree,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Tự do trong thành phố (không cần địa điểm)',
                  style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: GtSpace.s2),
              GtButton(
                label: state.free ? 'Dùng tự do trong thành phố' : 'Chọn địa điểm này',
                onPressed: canConfirm ? onConfirm : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
