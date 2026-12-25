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

  Widget _status(BuildContext context, {required String title, String? hint, String? body}) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
        if (hint != null) ...[
          const SizedBox(height: GtSpace.s2),
          Text(hint, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
        ],
        if (body != null && body.isNotEmpty) ...[
          const SizedBox(height: GtSpace.s2),
          Text(body, style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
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
      return _column(context, _status(context, title: mission.title, body: msg.body), [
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
        _status(context, title: msg.title.isEmpty ? mission.title : msg.title, body: body),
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
          body: state.weakSignal ? null : mission.title,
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
        body: mission.address ?? mission.title,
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

  Widget _column(BuildContext context, Widget status, List<Widget> buttons) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (mission.group case final group?) ...[
        _GroupLine(name: group.name),
        const SizedBox(height: GtSpace.s3),
      ],
      status,
      const SizedBox(height: GtSpace.s4),
      for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(height: GtSpace.s2), b],
    ],
  );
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// STT 2: bản đồ cố định (BR không kéo, không zoom ở MVP), ghim nhiệm vụ, vùng check-in và vị trí
/// của người chơi.
class _CheckinMap extends ConsumerWidget {
  const _CheckinMap({required this.mission, required this.fix});

  final MissionDetail mission;
  final CheckinFix? fix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gtOnPhoto;
    final pin = context.gtMapPin;
    final point = switch ((mission.latitude, mission.longitude)) {
      (final lat?, final lng?) => LatLng(lat, lng),
      _ => null,
    };
    final me = fix == null ? null : LatLng(fix!.latitude, fix!.longitude);
    final area = mission.area;
    final center = point ?? me ?? const LatLng(0, 0);
    if (point == null && me == null && area == null) return ColoredBox(color: c.surfaceSunken);

    return ExcludeSemantics(
      child: FlutterMap(
        // Đổi key khi có vị trí đầu tiên của nhiệm vụ tự do để căn lại khung nhìn
        key: ValueKey(point == null && me != null),
        options: MapOptions(
          initialCenter: center,
          initialZoom: 16,
          initialCameraFit: point != null || me != null || area == null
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
          if (point != null)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: point,
                  radius: (mission.radiusM ?? 0).toDouble(),
                  useRadiusInMeter: true,
                  color: pin.withValues(alpha: 0.14),
                  borderColor: pin,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
          MarkerLayer(
            markers: [
              if (point != null)
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: GtIcon(GtIconName.pin, size: 40, color: pin),
                ),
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
            ],
          ),
        ],
      ),
    );
  }
}
