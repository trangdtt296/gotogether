/// APP-19 Xem lại ảnh và gửi – docs/srs/APP-19.md
///
/// Chưa làm: APP-20 (Hoàn thành, KAN-56) và APP-21 (KAN-57) đang là khung tạm. Điểm, tem, voucher,
/// thông báo đẩy (BR-03, BR-04) làm ở các ticket tem, xếp hạng, thông báo.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app19_submit_controller.dart';
import 'package:material_ui/material_ui.dart';

class App19ReviewScreen extends ConsumerStatefulWidget {
  const App19ReviewScreen({super.key, required this.args, required this.photo});

  final App18Args args;
  final DualPhoto photo;

  @override
  ConsumerState<App19ReviewScreen> createState() => _App19ReviewScreenState();
}

class _App19ReviewScreenState extends ConsumerState<App19ReviewScreen> {
  Timer? _clock;
  Duration _remaining = Duration.zero;
  bool _networkBanner = false;
  bool _leaving = false;

  App18Args get _args => widget.args;

  @override
  void initState() {
    super.initState();
    _remaining = captureRemaining(_args.deadline, DateTime.now());
    // BR-03: đồng hồ dùng chung với APP-18, tính theo mốc hết giờ
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted || _leaving) return;
    final left = captureRemaining(_args.deadline, DateTime.now());
    // E1, E3: hết giờ mà chưa gửi thì mở APP-21 (đang gửi dở thì chờ máy chủ quyết định, BR-05)
    if (left == Duration.zero && !ref.read(app19SubmittingProvider)) {
      _fail('MSG-21-04');
      return;
    }
    if (captureClockLabel(left) != captureClockLabel(_remaining)) {
      setState(() => _remaining = left);
    } else {
      _remaining = left;
    }
  }

  void _dropPhoto() =>
      unawaited(File(widget.photo.path).delete().catchError((Object _) => File('')));

  void _fail(String msgCode, [Map<String, dynamic> params = const {}]) {
    _leaving = true;
    _clock?.cancel();
    _dropPhoto();
    context.pushReplacement(
      Routes.app21Failed(_args.missionId),
      extra: App21Args(
        missionId: _args.missionId,
        groupId: _args.groupId,
        code: msgCode,
        params: params,
      ),
    );
  }

  // A1, AC-02, AC-03: bỏ ảnh, về camera sau; đồng hồ không reset (cùng mốc hết giờ)
  void _retake() {
    if (_leaving || ref.read(app19SubmittingProvider)) return;
    ref.read(analyticsTrackerProvider).track('photo_retake', {});
    _leaving = true;
    _clock?.cancel();
    _dropPhoto();
    context.pushReplacement(Routes.app18Capture(_args.missionId), extra: _args);
  }

  // E3: "Hủy" thì bỏ lượt, về APP-09
  void _cancel() {
    _leaving = true;
    _clock?.cancel();
    _dropPhoto();
    context.go(Routes.app09Mission(_args.missionId));
  }

  // AC-01
  Future<void> _send() async {
    if (_leaving || ref.read(app19SubmittingProvider)) return;
    setState(() => _networkBanner = false);
    showGtToast(msgBody(MsgCode.MSG_19_02), tone: GtTone.info);
    final outcome = await ref
        .read(app19SubmittingProvider.notifier)
        .submit(_args, widget.photo, secondsLeft: _remaining.inSeconds);
    if (!mounted || _leaving) return;
    switch (outcome) {
      case SubmitDone():
        _leaving = true;
        _clock?.cancel();
        // APP-20 còn dùng ảnh cho thẻ ảnh kép và ảnh chia sẻ, nên giữ file, APP-20 tự xóa khi đóng
        context.pushReplacement(
          Routes.app20Done(_args.missionId),
          extra: App20Args(result: outcome.result, photo: widget.photo, groupId: _args.groupId),
        );
      case SubmitNetworkError():
        setState(() => _networkBanner = true); // MSG-19-03
      case SubmitServerError():
        await _serverError(); // MSG-19-04
      case SubmitFaceReject():
        _retake();
      case SubmitRejected(:final msgCode, :final params):
        _fail(msgCode, params);
    }
  }

  Future<void> _serverError() async {
    final msg = msgInfo(MsgCode.MSG_19_04);
    final labels = msg.buttonLabels; // [Hủy, Thử lại]
    final retry = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: labels.last,
      cancelLabel: labels.first,
      icon: GtIconName.warning,
      tone: GtTone.warning,
    );
    if (!mounted || _leaving) return;
    if (retry ?? false) {
      unawaited(_send());
    } else {
      _cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final submitting = ref.watch(app19SubmittingProvider);
    final warn = _remaining <= captureWarnBefore;
    final msg19 = msgInfo(MsgCode.MSG_19_03);
    final msg47 = msgInfo(MsgCode.MSG_47_01);
    final labels = msg19.buttonLabels; // [Hủy, Thử lại]

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _retake();
      },
      child: Scaffold(
        bottomNavigationBar: GtBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // STT 4
              GtButton(
                label: 'Gửi và hoàn thành',
                isLoading: submitting,
                onPressed: submitting ? null : () => unawaited(_send()),
              ),
              const SizedBox(height: GtSpace.s2),
              // STT 3
              GtButton.secondary(label: 'Chụp lại', onPressed: submitting ? null : _retake),
            ],
          ),
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(GtSpace.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Xem lại ảnh',
                      style: GtTextStyles.displayMd.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: GtSpace.s4),
                    // STT 1: ảnh kép lớn kèm nhãn "Còn m:ss"
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(GtRadius.lg),
                            child: Image.file(File(widget.photo.path), fit: BoxFit.cover),
                          ),
                          Positioned(
                            right: GtSpace.s3,
                            top: GtSpace.s3,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: warn
                                    ? context.gtOnPhoto.danger
                                    : context.gtOnPhoto.surfaceScrim,
                                borderRadius: BorderRadius.circular(GtRadius.pill),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: GtSpace.s3,
                                  vertical: GtSpace.s1,
                                ),
                                child: Text(
                                  'Còn ${captureClockLabel(_remaining)}',
                                  style: GtTextStyles.labelMd.copyWith(
                                    color: context.gtOnPhoto.surfaceCard,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: GtSpace.s3),
                    // Luồng chính bước 2: AI đã kiểm tra số khuôn mặt (không hiện thành viên)
                    GtBanner(
                      tone: GtTone.success,
                      message: 'Đã kiểm tra: thấy ${widget.photo.faceCount} khuôn mặt trong ảnh.',
                    ),
                  ],
                ),
              ),
            ),
            // E3, MSG-19-03: banner MSG-47-01 ở đầu màn hình, giữ nguyên ảnh đang xem
            if (_networkBanner)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: GtNetworkBanner(
                  title: msg47.title,
                  message: msg19.body,
                  retryLabel: labels.last,
                  onRetry: () => unawaited(_send()),
                  onDismiss: _cancel,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
