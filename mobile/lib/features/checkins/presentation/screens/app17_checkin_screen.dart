/// APP-17 Check-in vị trí – docs/srs/APP-17.md
///
/// Chưa làm: APP-21 (màn thất bại, KAN-57) đang là khung tạm.
/// Check-in hợp lệ thì mở APP-18; bị từ chối thì hiện lý do ngay tại màn hình này.
/// Nhiệm vụ bí mật / Premium phát triển sau (QĐ-65).
library;

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app17_checkin_controller.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/missions/presentation/controllers/app09_mission_controller.dart';
import 'package:gotogether/features/missions/presentation/widgets/mission_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class App17CheckinScreen extends ConsumerStatefulWidget {
  const App17CheckinScreen({super.key, required this.missionId, required this.groupId});

  final int missionId;
  final int groupId;

  @override
  ConsumerState<App17CheckinScreen> createState() => _App17CheckinScreenState();
}

class _App17CheckinScreenState extends ConsumerState<App17CheckinScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // AC-04: quay lại từ Cài đặt thì đọc lại quyền
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(app17CheckinProvider(widget.missionId).notifier).refreshPermission());
    }
  }

  // AC-05
  void _back() => context.canPop() ? context.pop() : context.go(Routes.app07Home);

  // AC-01, AC-08
  Future<void> _submit() async {
    final result = await ref
        .read(app17CheckinProvider(widget.missionId).notifier)
        .submit(widget.groupId);
    if (!mounted) return;
    if (result == null) {
      // APP-21: máy chủ từ chối theo MSG-21-xx thì mở màn hình lý do (BR-01), giữ nguyên MSG-17-03/04
      final failure = ref.read(app17CheckinProvider(widget.missionId)).failure;
      final code = failure?.msgCode;
      if (code != null && code.startsWith('MSG-21')) {
        ref.read(app17CheckinProvider(widget.missionId).notifier).clearFailure();
        context.pushReplacement(
          Routes.app21Failed(widget.missionId),
          extra: App21Args(
            missionId: widget.missionId,
            groupId: widget.groupId,
            code: code,
            params: failure!.params,
          ),
        );
      }
      return;
    }
    // AC-01: chuyển thẳng APP-18 (khung tạm, KAN-54; sẽ đếm ngược tới result.submitDeadlineAt)
    context.pushReplacement(
      Routes.app18Capture(widget.missionId),
      extra: App18Args(
        missionId: widget.missionId,
        groupId: widget.groupId,
        attemptId: result.attemptId,
        minFaces: result.minFaces,
        // BR-03: thời lượng do máy chủ tính, đếm từ lúc nhận kết quả
        deadline: DateTime.now().add(result.submitDeadlineAt.difference(result.checkinAt)),
      ),
    );
  }

  // AC-02: mở ứng dụng bản đồ của máy
  Future<void> _directions(MissionDetail m) async {
    final destination = '${m.latitude},${m.longitude}';
    final uri = Theme.of(context).platform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', {'daddr': destination})
        : Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination});
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final mission = ref.watch(app09MissionProvider(widget.missionId)).value;
    final state = ref.watch(app17CheckinProvider(widget.missionId));
    final failure = state.failure;
    final code = failure == null ? null : failureCode(failure);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                if (mission == null)
                  ColoredBox(color: c.surfaceSunken, child: const SizedBox.expand())
                else
                  _CheckinMap(mission: mission, fix: state.fix),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(GtSpace.s3),
                    child: GtBackButton(onPressed: _back),
                  ),
                ),
                // MSG-17-04: kèm banner MSG-47-01
                if (code == MsgCode.MSG_17_04)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GtNetworkBanner(
                      title: msgInfo(MsgCode.MSG_47_01).title,
                      message: msgInfo(MsgCode.MSG_47_01).body,
                      onRetry: _submit,
                      onDismiss: () =>
                          ref.read(app17CheckinProvider(widget.missionId).notifier).clearFailure(),
                    ),
                  ),
              ],
            ),
          ),
          GtBottomBar(
            child: mission == null
                ? const GtSkeletonList()
                : _Panel(
                    mission: mission,
                    state: state,
                    code: code,
                    failure: failure,
                    groupId: widget.groupId,
                    onSubmit: _submit,
                    onDirections: () => unawaited(_directions(mission)),
                    onSettings: () => unawaited(ref.read(appPermissionsProvider).openSettings()),
                    onRetryLocal: () =>
                        ref.read(app17CheckinProvider(widget.missionId).notifier).clearFailure(),
                    onHome: () => context.go(Routes.app07Home),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Khoảng cách tới điểm nhiệm vụ (m); `null` với nhiệm vụ tự do.
double? checkinDistanceM(MissionDetail m, CheckinFix fix) {
  final lat = m.latitude;
  final lng = m.longitude;
  if (!m.singlePoint || lat == null || lng == null) return null;
  return Geolocator.distanceBetween(fix.latitude, fix.longitude, lat, lng);
}

/// V-03 phía máy: trong bán kính (một điểm) hoặc trong vùng thành phố (tự do). Máy chủ kiểm tra lại.
bool checkinInRange(MissionDetail m, CheckinFix fix) {
  final d = checkinDistanceM(m, fix);
  if (d != null) return m.radiusM == null || d <= m.radiusM!;
  final a = m.area;
  if (a == null) return true;
  return fix.latitude >= a.minLat &&
      fix.latitude <= a.maxLat &&
      fix.longitude >= a.minLng &&
      fix.longitude <= a.maxLng;
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.mission,
    required this.state,
    required this.code,
    required this.failure,
    required this.groupId,
    required this.onSubmit,
    required this.onDirections,
    required this.onSettings,
    required this.onRetryLocal,
    required this.onHome,
  });

  final MissionDetail mission;
  final CheckinState state;
  final String? code;
  final AppFailure? failure;
  final int groupId;
  final VoidCallback onSubmit;
  final VoidCallback onDirections;
  final VoidCallback onSettings;
  final VoidCallback onRetryLocal;
  final VoidCallback onHome;

  Widget _status(BuildContext context, {String? title, String? hint, String? body}) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Text(title, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
        if (hint != null) ...[
          const SizedBox(height: GtSpace.s2),
          Text(hint, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
        ],
        if (body != null && body.isNotEmpty) ...[
          if (title != null) const SizedBox(height: GtSpace.s2),
          Text(
            body,
            style: GtTextStyles.bodyMd.copyWith(
              color: title == null ? c.textPrimary : c.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final perm = state.permission;
    final fix = state.fix;

    // V-01, MSG-17-01
    if (perm == AppPermissionState.denied || perm == AppPermissionState.approximate) {
      final msg = msgInfo(MsgCode.MSG_17_01);
      return _column(context, _status(context, body: msg.body), [
        GtButton(label: msg.buttons, onPressed: onSettings),
      ]);
    }

    // Lỗi lần gửi: MSG-17-03 / 17-04 (Thử lại) hoặc lý do máy chủ từ chối MSG-21-xx
    final failureCode = code;
    if (failureCode != null) {
      final msg = msgInfo(failureCode);
      final rejection = failureCode.startsWith('MSG-21');
      final retryable =
          !rejection || failureCode == MsgCode.MSG_21_01 || failureCode == MsgCode.MSG_21_03;
      final body = _fillRejection(msg.body, failure!.params);
      return _column(
        context,
        _status(context, title: msg.title.isEmpty ? null : msg.title, body: body),
        [
          if (failureCode == MsgCode.MSG_21_10)
            GtButton(
              label: 'Mời thêm bạn',
              onPressed: () => context.push(Routes.app13Invite(groupId)),
            ),
          if (retryable)
            GtButton(
              label: 'Thử lại',
              isLoading: state.submitting,
              onPressed: rejection ? onRetryLocal : onSubmit,
            )
          else
            GtButton.secondary(label: 'Về trang chủ', onPressed: onHome),
        ],
      );
    }

    // V-02: chưa có vị trí đủ chính xác
    if (perm == null || fix == null || !state.preciseEnough) {
      return _column(
        context,
        _status(
          context,
          title: state.weakSignal ? msgInfo(MsgCode.MSG_17_02).body : 'Đang xác định vị trí…',
        ),
        const [GtButton(label: 'Check-in', onPressed: null)],
      );
    }

    final inRange = checkinInRange(mission, fix);
    final d = checkinDistanceM(mission, fix);
    final title = d == null
        ? (inRange ? 'Bạn đang ở ${mission.cityName}' : 'Bạn đang ở ngoài ${mission.cityName}')
        : (inRange ? 'Đã tới nơi (cách ${d.round()} m)' : 'Còn cách khoảng ${d.round()} m');
    return _column(
      context,
      _status(
        context,
        title: title,
        // A1: ngoài vùng thì báo cần lại gần bao nhiêu, bán kính theo từng nhiệm vụ (BR-01)
        hint: !inRange && mission.singlePoint
            ? 'Lại gần trong ${mission.radiusM} m để check-in.'
            : null,
      ),
      [
        GtButton(
          label: 'Check-in',
          isLoading: state.submitting,
          onPressed: inRange ? onSubmit : null,
        ),
        // A1: ngoài vùng thì chỉ đường tới điểm nhiệm vụ
        if (!inRange && mission.singlePoint)
          GtButton.secondary(label: 'Chỉ đường', onPressed: onDirections),
      ],
    );
  }

  /// Điền chỗ trống MSG-21-xx; APP-21 (KAN-57) sẽ thay phần này.
  String _fillRejection(String body, Map<String, dynamic> params) => fillMsgParams(body, {
    ...params,
    'địa điểm': mission.address ?? mission.title,
    'Tên': 'Một thành viên',
    'giờ': 'trước đó',
  });

  /// Thông tin ở trên, nút ghim ở dưới. Chữ hệ thống lớn thì phần thông tin cuộn, nút luôn bấm được.
  Widget _column(BuildContext context, Widget status, List<Widget> buttons) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MissionInfo(mission: mission),
                const SizedBox(height: GtSpace.s2),
                if (mission.group case final group?) ...[
                  _GroupLine(name: group.name),
                  const SizedBox(height: GtSpace.s3),
                ],
                status,
              ],
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s4),
        for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(height: GtSpace.s2), b],
      ],
    ),
  );
}

/// STT 1: độ khó, tên nhiệm vụ, địa điểm / khu vực.
class _MissionInfo extends StatelessWidget {
  const _MissionInfo({required this.mission});

  final MissionDetail mission;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: GtSpace.s2,
          runSpacing: GtSpace.s1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GtDifficultyBadge(difficulty: mission.difficulty),
            Text(mission.title, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
          ],
        ),
        const SizedBox(height: GtSpace.s1),
        Text(
          mission.singlePoint
              ? mission.address ?? mission.cityName
              : 'Bất kỳ đâu ở ${mission.cityName}',
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// STT 4: nhóm được tính, chỉ hiển thị (A3).
class _GroupLine extends StatelessWidget {
  const _GroupLine({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final style = GtTextStyles.bodyMd.copyWith(color: c.textSecondary);
    return Row(
      children: [
        GtIcon(GtIconName.group, size: 20, color: c.textSecondary),
        const SizedBox(width: GtSpace.s2),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'Làm cho nhóm ',
              children: [
                TextSpan(
                  text: name,
                  style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: style,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// STT 2, 3: bản đồ không kéo, không zoom (MVP), tự căn để thấy cả vùng check-in và người chơi.
class _CheckinMap extends ConsumerStatefulWidget {
  const _CheckinMap({required this.mission, required this.fix});

  final MissionDetail mission;
  final CheckinFix? fix;

  @override
  ConsumerState<_CheckinMap> createState() => _CheckinMapState();
}

class _CheckinMapState extends ConsumerState<_CheckinMap> {
  /// Lệch ít hơn mức này thì giữ nguyên khung nhìn, tránh bản đồ giật theo từng lần đọc GPS.
  static const _zoomTolerance = 0.75;

  final _map = MapController();
  bool _ready = false;

  LatLng? get _point => switch ((widget.mission.latitude, widget.mission.longitude)) {
    (final lat?, final lng?) => LatLng(lat, lng),
    _ => null,
  };

  LatLng? get _me => switch (widget.fix) {
    final fix? => LatLng(fix.latitude, fix.longitude),
    null => null,
  };

  @override
  void didUpdateWidget(_CheckinMap old) {
    super.didUpdateWidget(old);
    if (old.fix != widget.fix) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow(firstFix: old.fix == null));
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  CameraFit? _fit(EdgeInsets safeArea) {
    final point = _point;
    final me = _me;
    final area = widget.mission.area;
    final LatLngBounds bounds;
    if (point != null) {
      final radius = (widget.mission.radiusM ?? 0).toDouble();
      const distance = Distance();
      bounds = LatLngBounds.fromPoints([
        for (final bearing in const [0.0, 90.0, 180.0, 270.0])
          distance.offset(point, radius, bearing),
        ?me,
      ]);
    } else if (me != null) {
      // Nhiệm vụ tự do: theo người chơi
      return CameraFit.coordinates(coordinates: [me], maxZoom: 16);
    } else if (area != null) {
      return CameraFit.bounds(
        bounds: LatLngBounds(LatLng(area.minLat, area.minLng), LatLng(area.maxLat, area.maxLng)),
      );
    } else {
      return null;
    }
    // Chừa chỗ cho nút quay lại và ghim cao 40
    return CameraFit.bounds(
      bounds: bounds,
      maxZoom: 17,
      padding: const EdgeInsets.all(GtSpace.s10) + EdgeInsets.only(top: safeArea.top),
    );
  }

  /// Căn lại khi mới có vị trí, khi người chơi ra khỏi khung nhìn hoặc khi đã lại gần nhiều.
  void _follow({bool firstFix = false}) {
    final me = _me;
    if (!mounted || !_ready || me == null) return;
    final fit = _fit(MediaQuery.paddingOf(context));
    if (fit == null) return;
    final camera = _map.camera;
    final target = fit.fit(camera);
    if (firstFix ||
        !camera.visibleBounds.contains(me) ||
        (target.zoom - camera.zoom).abs() > _zoomTolerance) {
      _map.move(target.center, target.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gtOnPhoto;
    final pin = context.gtMapPin;
    final mission = widget.mission;
    final fix = widget.fix;
    final point = _point;
    final me = _me;
    final fit = _fit(MediaQuery.paddingOf(context));
    if (fit == null) return ColoredBox(color: c.surfaceSunken);

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCameraFit: fit,
              onMapReady: () {
                _ready = true;
                WidgetsBinding.instance.addPostFrameCallback((_) => _follow(firstFix: true));
              },
              backgroundColor: c.surfaceSunken,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: ref.watch(appEnvProvider).mapTileUrl,
                userAgentPackageName: 'vn.gotogether.gotogether',
              ),
              CircleLayer(
                circles: [
                  if (point != null)
                    CircleMarker(
                      point: point,
                      radius: (mission.radiusM ?? 0).toDouble(),
                      useRadiusInMeter: true,
                      color: pin.withValues(alpha: 0.14),
                      borderColor: pin,
                      borderStrokeWidth: 2,
                    ),
                  // STT 3: vòng sai số của vị trí
                  if (me != null)
                    CircleMarker(
                      point: me,
                      radius: fix!.accuracyM,
                      useRadiusInMeter: true,
                      color: c.info.withValues(alpha: 0.2),
                      borderColor: c.info,
                      borderStrokeWidth: 1,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  if (me != null)
                    Marker(
                      point: me,
                      width: 20,
                      height: 20,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.info,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.surfaceCard, width: 3),
                        ),
                      ),
                    ),
                  // Ghim vẽ sau để chấm vị trí không che khi đã tới nơi
                  if (point != null)
                    Marker(
                      point: point,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: GtIcon(GtIconName.pin, size: 40, color: pin),
                    ),
                ],
              ),
            ],
          ),
        ),
        const Positioned(right: GtSpace.s1, bottom: GtSpace.s1, child: MapLabel('© OpenStreetMap')),
      ],
    );
  }
}
