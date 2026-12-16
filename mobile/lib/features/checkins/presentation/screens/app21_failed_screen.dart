/// APP-21 Không hoàn thành được – docs/srs/APP-21.md
///
/// Một màn hình dùng chung cho mọi lý do (BR-01). MSG-21-13 (Premium) chưa làm (QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/missions/presentation/controllers/app09_mission_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class App21FailedScreen extends ConsumerStatefulWidget {
  const App21FailedScreen({super.key, required this.args});

  final App21Args args;

  @override
  ConsumerState<App21FailedScreen> createState() => _App21FailedScreenState();
}

class _App21FailedScreenState extends ConsumerState<App21FailedScreen> {
  late final String _code = failCodeOf(widget.args.code);

  @override
  void initState() {
    super.initState();
    // mission_fail
    ref.read(analyticsTrackerProvider).track('mission_fail', {'code': _code});
  }

  int get _missionId => widget.args.missionId;

  void _later() => context.go(Routes.app09Mission(_missionId)); // AC-02, AC-03
  void _home() => context.go(Routes.app07Home);

  Future<void> _openMap(MissionDetail? m) async {
    if (m?.latitude == null || m?.longitude == null) return;
    final destination = '${m!.latitude},${m.longitude}';
    final uri = Theme.of(context).platform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', {'daddr': destination})
        : Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination});
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  // AC-01, AC-02, BR-02
  void _run(FailAction action, MissionDetail? mission) {
    switch (action) {
      case FailAction.retry:
        context.pushReplacement(Routes.app17Checkin(_missionId, widget.args.groupId));
      case FailAction.openMap:
        unawaited(_openMap(mission));
      case FailAction.later:
        _later();
      case FailAction.home:
        _home();
      case FailAction.viewStamp:
        unawaited(context.push(Routes.app23Stamp(_missionId), extra: 'failed'));
      case FailAction.invite:
        unawaited(context.push(Routes.app13Invite(widget.args.groupId)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final mission = ref.watch(app09MissionProvider(_missionId)).value;
    final msg = msgInfo(_code);
    final spec = failSpecOf(_code);
    final labels = msg.buttonLabels;
    final tone = gtToneColors(c, spec.tone);
    final body = fillMsgParams(msg.body, {
      // MSG-21-01: máy chủ trả khoảng cách và bán kính, địa điểm do app điền
      'địa điểm': mission?.address ?? mission?.title ?? 'điểm nhiệm vụ',
      // MSG-21-06 khi máy chủ chưa kịp trả tên và giờ (hai thành viên gửi cùng lúc)
      'Tên': 'Một thành viên',
      'giờ': 'trước đó',
      ...widget.args.params,
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _later(); // AC-03
      },
      child: Scaffold(
        backgroundColor: c.surfaceApp,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s4, 0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GtBackButton(onPressed: _later),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // STT 1
                          ExcludeSemantics(
                            child: Container(
                              width: 96,
                              height: 96,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: tone.tint, shape: BoxShape.circle),
                              child: GtIcon(spec.icon, size: 48, color: tone.text),
                            ),
                          ),
                          const SizedBox(height: GtSpace.s6),
                          // STT 2
                          Semantics(
                            header: true,
                            child: Text(
                              msg.title,
                              textAlign: TextAlign.center,
                              style: GtTextStyles.displayLg.copyWith(color: c.textPrimary),
                            ),
                          ),
                          const SizedBox(height: GtSpace.s3),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: GtTextStyles.bodyLg.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: GtBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // STT 3: nút chính
              GtButton(label: labels.first, onPressed: () => _run(spec.actions.first, mission)),
              // STT 4: nút phụ (nút chữ), theo lý do
              if (spec.actions.length > 1) ...[
                const SizedBox(height: GtSpace.s2),
                GtButton.ghost(label: labels[1], onPressed: () => _run(spec.actions[1], mission)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
