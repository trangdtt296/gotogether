import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// STT 4: bản đồ chỉ để xem. Một điểm: ghim và vùng check-in; tự do: vùng thành phố.
class MissionMap extends ConsumerWidget {
  const MissionMap({super.key, required this.mission});

  final MissionDetail mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gtOnPhoto;
    final pin = context.gtMapPin;
    final point = switch ((mission.latitude, mission.longitude)) {
      (final lat?, final lng?) => LatLng(lat, lng),
      _ => null,
    };
    final area = mission.area;
    // Thành phố chưa gán ranh giới thì không có gì để vẽ
    if (point == null && area == null) return ColoredBox(color: c.surfaceSunken);
    final radius = (mission.radiusM ?? 0).toDouble();

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: point ?? const LatLng(0, 0),
              initialZoom: 16,
              initialCameraFit: point != null || area == null
                  ? null
                  : CameraFit.bounds(
                      bounds: LatLngBounds(
                        LatLng(area.minLat, area.minLng),
                        LatLng(area.maxLat, area.maxLng),
                      ),
                    ),
              backgroundColor: c.surfaceSunken,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: ref.watch(appEnvProvider).mapTileUrl,
                userAgentPackageName: 'vn.gotogether.gotogether',
              ),
              if (point != null) ...[
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: point,
                      radius: radius,
                      useRadiusInMeter: true,
                      color: pin.withValues(alpha: 0.14),
                      borderColor: pin,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 40,
                      height: 40,
                      // Mũi ghim nằm đúng vị trí
                      alignment: Alignment.topCenter,
                      child: GtIcon(GtIconName.pin, size: 40, color: pin),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (!mission.singlePoint) Center(child: MapLabel('Bất kỳ đâu ở ${mission.cityName}')),
        const Positioned(right: GtSpace.s1, bottom: GtSpace.s1, child: MapLabel('© OpenStreetMap')),
      ],
    );
  }
}

/// Nhãn nhỏ trên bản đồ. Mọi bản đồ dùng ảnh OpenStreetMap phải ghi nguồn bằng nhãn này.
class MapLabel extends StatelessWidget {
  const MapLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2, vertical: 2),
        child: Text(text, style: GtTextStyles.caption.copyWith(color: c.textPrimary)),
      ),
    );
  }
}
