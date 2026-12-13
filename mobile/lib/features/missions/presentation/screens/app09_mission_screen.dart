/// APP-09 Chi tiết nhiệm vụ – docs/srs/APP-09.md
///
/// Chưa làm: APP-17 (Làm nhiệm vụ) và APP-23 (Xem tem). Nhãn Tài trợ, voucher và nhiệm vụ bí mật
/// phát triển sau (quyết định 04/12/2026, QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/missions/presentation/controllers/app09_mission_controller.dart';
import 'package:gotogether/features/missions/presentation/widgets/mission_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class App09MissionScreen extends ConsumerStatefulWidget {
  const App09MissionScreen({super.key, required this.missionId});

  final int missionId;

  @override
  ConsumerState<App09MissionScreen> createState() => _App09MissionScreenState();
}

class _App09MissionScreenState extends ConsumerState<App09MissionScreen> {
  bool _covered = false;
  bool _bannerDismissed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A5: quay về từ APP-12 / 13 / 14 thì tải lại trạng thái nhóm
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && _covered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reload();
      });
    }
    _covered = !visible;
  }

  void _reload() {
    setState(() => _bannerDismissed = false);
    ref.invalidate(app09MissionProvider(widget.missionId));
  }

  // AC-07: mở từ link / thông báo thì không có màn trước, về APP-07
  void _back() => context.canPop() ? context.pop() : context.go(Routes.app07Home);

  // E1: nhiệm vụ đã bị gỡ (MSG-09-03)
  Future<void> _showRemoved() async {
    final msg = msgInfo(MsgCode.MSG_09_03);
    await showGtDialog(context, title: msg.title, body: msg.body, confirmLabel: msg.buttons);
    if (mounted) context.go(Routes.app07Home);
  }

  @override
  Widget build(BuildContext context) {
    final provider = app09MissionProvider(widget.missionId);
    ref.listen(provider, (_, next) {
      if (next case AsyncError(error: AppFailure(msgCode: MsgCode.MSG_09_03))
          when !next.isLoading) {
        unawaited(_showRemoved());
      }
    });
    final state = ref.watch(provider);
    final mission = state.hasError ? null : state.value;
    final error = state.hasError && !state.isLoading ? state.error : null;
    final removed = error is AppFailure && error.msgCode == MsgCode.MSG_09_03;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfacePage,
      bottomNavigationBar: mission == null ? null : _BottomBar(mission: mission),
      body: Stack(
        children: [
          if (mission != null)
            _Content(mission: mission)
          else if (error == null)
            const SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(GtSpace.s6, 72, GtSpace.s6, 0),
                child: GtSkeletonList(),
              ),
            ),
          // STT 1, 2
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(GtSpace.s3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RoundButton(icon: GtIconName.arrowLeft, label: 'Quay lại', onTap: _back),
                  if (mission != null) _ShareButton(mission: mission),
                ],
              ),
            ),
          ),
          // E2: banner MSG-47-01 / 47-08, nội dung để rỗng
          if (error != null && !removed && !_bannerDismissed)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: GtNetworkBanner(
                title: ErrorBanner.fromError(error).msg.title,
                message: ErrorBanner.fromError(error).msg.body,
                onRetry: _reload,
                onDismiss: () => setState(() => _bannerDismissed = true),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, required this.onTap});

  final GtIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: c.surfaceCard,
        shape: CircleBorder(side: BorderSide(color: c.borderHairline, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: GtSize.touchMin,
            child: Center(child: GtIcon(icon, color: c.textPrimary)),
          ),
        ),
      ),
    );
  }
}

/// STT 2, A2, AC-05: chia sẻ câu mời. Không kèm link (như QĐ-76: chưa có tên miền để mở).
class _ShareButton extends ConsumerWidget {
  const _ShareButton({required this.mission});

  final MissionDetail mission;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final tracker = ref.read(analyticsTrackerProvider);
    // iPad cần vị trí neo bảng chia sẻ
    final box = context.findRenderObject() as RenderBox?;
    final result = await SharePlus.instance.share(
      ShareParams(
        text: 'Tuần này đi cái này không? ${mission.title}',
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
    tracker.track('mission_share', {'missionId': mission.id, 'target': result.raw});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _RoundButton(
    icon: GtIconName.externalLink,
    label: 'Chia sẻ nhiệm vụ',
    onTap: () => unawaited(_share(context, ref)),
  );
}

class _Content extends ConsumerWidget {
  const _Content({required this.mission});

  final MissionDetail mission;

  // AC-04, A1: mở ứng dụng bản đồ của máy
  Future<void> _directions(BuildContext context, WidgetRef ref) async {
    ref.read(analyticsTrackerProvider).track('mission_directions', {'missionId': mission.id});
    final destination = '${mission.latitude},${mission.longitude}';
    final uri = Theme.of(context).platform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', {'daddr': destination})
        : Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination});
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(height: 260, child: MissionMap(mission: mission)),
        Padding(
          padding: const EdgeInsets.all(GtSpace.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STT 5
              Wrap(
                spacing: GtSpace.s2,
                runSpacing: GtSpace.s2,
                children: [
                  GtDifficultyBadge(
                    difficulty: mission.difficulty,
                    points: '+${mission.points} điểm',
                  ),
                  GtBadge(
                    label: mission.singlePoint ? 'Một điểm' : 'Tự do',
                    icon: mission.singlePoint ? GtIconName.pin : GtIconName.group,
                  ),
                ],
              ),
              const SizedBox(height: GtSpace.s3),
              // STT 6, 7: hiện đầy đủ, không cắt
              Text(mission.title, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
              const SizedBox(height: GtSpace.s2),
              Text(
                mission.description,
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: GtSpace.s4),
              // STT 8, 9
              GtCard(
                padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: GtIconName.pin,
                      label: mission.singlePoint ? 'Địa điểm' : 'Khu vực',
                      value: mission.singlePoint
                          ? mission.address ?? mission.cityName
                          : 'Bất kỳ đâu ở ${mission.cityName}',
                      action: mission.singlePoint && mission.latitude != null
                          ? GtButton.ghost(
                              label: 'Chỉ đường',
                              compact: true,
                              onPressed: () => unawaited(_directions(context, ref)),
                            )
                          : null,
                    ),
                    Divider(height: 1, color: c.borderHairline),
                    _InfoRow(
                      icon: GtIconName.clock,
                      label: 'Hạn',
                      value: _deadline(mission.deadline),
                    ),
                  ],
                ),
              ),
              // STT 14, BR-04
              if (mission.proposerName case final name?) ...[
                const SizedBox(height: GtSpace.s3),
                Text('Đề xuất: $name', style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.action});

  final GtIconName icon;
  final String label;
  final String value;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GtSpace.s3),
      child: Row(
        children: [
          GtIcon(icon, size: GtSize.iconSm, color: c.brandCoral),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
                Text(value, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// STT 11, 12, 15: trạng thái nhóm và nút chính, ghim cuối màn hình (BR-05).
class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.mission});

  final MissionDetail mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final group = mission.group;
    final (String? status, List<Widget> buttons) = switch (mission.groupStatus) {
      // A4, AC-02
      MissionGroupStatus.completed => (
        '${group?.name} đã hoàn thành lúc ${_completedAt(mission.completedAt!)}',
        // TODO(KAN-59): mở APP-23 chi tiết tem.
        [GtButton.secondary(label: 'Xem tem', onPressed: () {})],
      ),
      // A6
      MissionGroupStatus.expired => (
        null,
        [GtButton(label: msgBody(MsgCode.MSG_09_02), onPressed: null)],
      ),
      MissionGroupStatus.pendingApproval => (
        null,
        [const GtButton(label: 'Đang chờ trưởng nhóm duyệt', onPressed: null)],
      ),
      // BR-10, V-03
      MissionGroupStatus.otherCity => (
        '${mission.otherGroupName} là nhóm ở ${mission.otherGroupCityName}. '
            'Nhiệm vụ ở ${mission.cityName} cần nhóm ở ${mission.cityName}.',
        _joinButtons(context, createLabel: 'Tạo nhóm ở ${mission.cityName}'),
      ),
      // A5, AC-03
      MissionGroupStatus.noGroup => (
        msgBody(MsgCode.MSG_09_01),
        _joinButtons(context, createLabel: 'Tạo nhóm'),
      ),
      // A7, AC-08, BR-11
      MissionGroupStatus.needMembers => (
        msgBody(MsgCode.MSG_09_05),
        [
          GtButton(
            label: msgInfo(MsgCode.MSG_09_05).buttons,
            onPressed: () => context.push(Routes.app13Invite(group!.id)),
          ),
        ],
      ),
      // AC-01, BR-07
      MissionGroupStatus.ready => (
        '${group?.name} chưa làm. Chụp ảnh kép tại nơi làm nhiệm vụ là xong.',
        [
          GtButton(
            label: 'Làm nhiệm vụ',
            onPressed: () {
              ref.read(analyticsTrackerProvider).track('mission_start', {
                'missionId': mission.id,
                'groupId': group!.id,
              });
              // TODO(KAN-53): mở APP-17 với nhiệm vụ và nhóm này.
            },
          ),
        ],
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        border: Border(top: BorderSide(color: c.borderHairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (status != null) ...[
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: GtSpace.s2),
              ],
              for (final (index, button) in buttons.indexed) ...[
                if (index > 0) const SizedBox(height: GtSpace.s2),
                button,
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _joinButtons(BuildContext context, {required String createLabel}) => [
    GtButton(
      label: createLabel,
      // A5 bước 2: tạo xong quay lại đúng nhiệm vụ này
      onPressed: () => context.push(Routes.app12CreateGroupAndReturn),
    ),
    GtButton.secondary(label: 'Nhập mã nhóm', onPressed: () => context.push(Routes.app14Join)),
  ];
}

const _weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

String _two(int v) => v.toString().padLeft(2, '0');

/// BR-08: "23:59 Chủ nhật, 23/11" theo giờ Việt Nam.
String _deadline(DateTime instant) {
  final t = toVietnamTime(instant);
  return '${_two(t.hour)}:${_two(t.minute)} ${_weekdays[t.weekday - 1]}, '
      '${_two(t.day)}/${_two(t.month)}';
}

String _completedAt(DateTime instant) {
  final t = toVietnamTime(instant);
  return '${_two(t.hour)}:${_two(t.minute)}, ${_two(t.day)}/${_two(t.month)}';
}
