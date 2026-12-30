/// APP-18 Chụp ảnh kép – docs/srs/APP-18.md
///
/// Chưa làm: APP-19 (Xem lại ảnh và gửi, KAN-55) và APP-21 (KAN-57) đang là khung tạm.
library;

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/data/dual_photo_service.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:material_ui/material_ui.dart';

enum _Phase { starting, ready, backShot, frontCountdown, processing }

class App18CaptureScreen extends ConsumerStatefulWidget {
  const App18CaptureScreen({super.key, required this.args});

  final App18Args args;

  @override
  ConsumerState<App18CaptureScreen> createState() => _App18CaptureScreenState();
}

class _App18CaptureScreenState extends ConsumerState<App18CaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  _Phase _phase = _Phase.starting;
  Timer? _clock;
  Duration _remaining = Duration.zero;
  bool _flashOn = false;
  bool _leaving = false;
  bool _dialogOpen = false;
  int _retakes = 0;
  int _countdown = frontCameraCountdownSeconds;
  String? _backPath;
  bool _waitingSettings = false;

  App18Args get _args => widget.args;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remaining = captureRemaining(_args.deadline, DateTime.now());
    // BR-03: đồng hồ tính theo mốc hết giờ, chạy ngầm cũng không dừng (E3)
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_leaving) return;
    if (state == AppLifecycleState.resumed) {
      _tick();
      if (_leaving) return;
      if (_waitingSettings) {
        _waitingSettings = false;
        unawaited(_start());
      } else if (_phase == _Phase.ready && _camera == null) {
        unawaited(_openCamera(CameraLensDirection.back));
      }
    } else if (state == AppLifecycleState.inactive && _phase == _Phase.ready) {
      unawaited(_closeCamera());
    }
  }

  // E2, E3: hết giờ thì đóng camera, mở APP-21
  void _tick() {
    if (!mounted || _leaving) return;
    final left = captureRemaining(_args.deadline, DateTime.now());
    if (left == Duration.zero) {
      unawaited(_expire());
      return;
    }
    // Chỉ vẽ lại khi nhãn đổi
    if (captureClockLabel(left) != captureClockLabel(_remaining)) {
      setState(() => _remaining = left);
    } else {
      _remaining = left;
    }
  }

  Future<void> _expire() async {
    _leaving = true;
    _clock?.cancel();
    await _closeCamera();
    if (!mounted) return;
    context.pushReplacement(
      Routes.app21Failed(_args.missionId),
      extra: App21Args(missionId: _args.missionId, groupId: _args.groupId, code: MsgCode.MSG_21_04),
    );
  }

  /// V-01, E1: quyền camera, rồi mở camera sau (E4 nếu lỗi).
  Future<void> _start() async {
    final perms = ref.read(appPermissionsProvider);
    var state = await perms.read(AppPermission.camera);
    if (state == AppPermissionState.notAsked) state = await perms.request(AppPermission.camera);
    if (!mounted || _leaving) return;
    if (state != AppPermissionState.granted) {
      await _askPermission();
      return;
    }
    await _openCamera(CameraLensDirection.back);
  }

  // MSG-18-01
  Future<void> _askPermission() async {
    final msg = msgInfo(MsgCode.MSG_18_01);
    final labels = msg.buttonLabels; // [Để sau, Mở Cài đặt]
    final openSettings = await _dialog(
      title: msg.title,
      body: msg.body,
      confirmLabel: labels.last,
      cancelLabel: labels.first,
    );
    if (!mounted) return;
    if (openSettings ?? false) {
      _waitingSettings = true;
      await perms.openSettings();
    } else {
      _exit();
    }
  }

  AppPermissions get perms => ref.read(appPermissionsProvider);

  Future<bool?> _dialog({
    required String title,
    required String body,
    required String confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) async {
    _dialogOpen = true;
    try {
      return await showGtDialog(
        context,
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
        icon: GtIconName.camera,
        tone: GtTone.warning,
      );
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _openCamera(CameraLensDirection lens) async {
    await _closeCamera();
    try {
      final cameras = await availableCameras();
      final description = cameras.firstWhere((c) => c.lensDirection == lens);
      final controller = CameraController(description, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (lens == CameraLensDirection.back) {
        await controller.setFlashMode(_flashOn ? FlashMode.always : FlashMode.off);
      }
      if (!mounted || _leaving) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        if (lens == CameraLensDirection.back) _phase = _Phase.ready;
      });
    } on Object {
      if (!mounted || _leaving) return;
      await _cameraError();
    }
  }

  // E4, MSG-18-03
  Future<void> _cameraError() async {
    final msg = msgInfo(MsgCode.MSG_18_03);
    await _dialog(title: msg.title, body: msg.body, confirmLabel: msg.buttons);
    if (mounted && !_leaving) {
      setState(() => _phase = _Phase.starting);
      await _openCamera(CameraLensDirection.back);
    }
  }

  Future<void> _closeCamera() async {
    final c = _camera;
    _camera = null;
    if (c != null) await c.dispose();
  }

  // AC-02, A2
  Future<void> _toggleFlash() async {
    final c = _camera;
    if (c == null || _phase != _Phase.ready) return;
    final next = !_flashOn;
    await c.setFlashMode(next ? FlashMode.always : FlashMode.off);
    if (mounted) setState(() => _flashOn = next);
  }

  // AC-01, BR-02: chụp camera sau, tự chuyển camera trước sau 3 giây, ghép và đếm khuôn mặt
  Future<void> _shoot() async {
    final back = _camera;
    if (back == null || _phase != _Phase.ready) return;
    setState(() => _phase = _Phase.backShot);
    try {
      final shot = await back.takePicture();
      _backPath = shot.path;
      if (!mounted || _leaving) return;
      setState(() {
        _phase = _Phase.frontCountdown;
        _countdown = frontCameraCountdownSeconds;
      });
      await _openCamera(CameraLensDirection.front);
      for (var n = frontCameraCountdownSeconds; n >= 1; n--) {
        if (!mounted || _leaving) return;
        setState(() => _countdown = n);
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      final front = _camera;
      if (front == null || !mounted || _leaving) return;
      final frontShot = await front.takePicture();
      if (!mounted || _leaving) return;
      setState(() => _phase = _Phase.processing);
      await _closeCamera();
      final photo = await ref
          .read(dualPhotoServiceProvider)
          .process(backPath: _backPath!, frontPath: frontShot.path);
      unawaited(File(_backPath!).delete().catchError((Object _) => File('')));
      unawaited(File(frontShot.path).delete().catchError((Object _) => File('')));
      if (!mounted || _leaving) return;
      await _afterProcessed(photo);
    } on Object {
      if (!mounted || _leaving) return;
      await _cameraError();
    }
  }

  // V-03, BR-07
  Future<void> _afterProcessed(DualPhoto photo) async {
    final tracker = ref.read(analyticsTrackerProvider);
    if (photo.faceCount >= _args.minFaces) {
      tracker.track('photo_capture', {
        'secondsLeft': _remaining.inSeconds,
        'retakes': _retakes,
        'faceCount': photo.faceCount,
      });
      _leaving = true;
      _clock?.cancel();
      context.pushReplacement(Routes.app19Review(_args.missionId), extra: (_args, photo));
      return;
    }
    // E5, MSG-18-04
    tracker.track('photo_face_reject', {'faceCount': photo.faceCount});
    unawaited(File(photo.path).delete().catchError((Object _) => File('')));
    final msg = msgInfo(MsgCode.MSG_18_04);
    await _dialog(
      title: msg.title,
      body: msgBody(MsgCode.MSG_18_04, {'số': _args.minFaces}),
      confirmLabel: msg.buttons,
    ); // AC-04
    if (!mounted || _leaving) return;
    _retakes++;
    setState(() => _phase = _Phase.starting);
    await _openCamera(CameraLensDirection.back);
  }

  // AC-03, A3: MSG-18-02
  Future<void> _confirmExit() async {
    if (_dialogOpen || _leaving) return;
    final msg = msgInfo(MsgCode.MSG_18_02);
    final labels = msg.buttonLabels; // [Ở lại, Dừng]
    final stop = await _dialog(
      title: msg.title,
      body: msg.body,
      confirmLabel: labels.last,
      cancelLabel: labels.first,
      destructive: true,
    );
    if (stop ?? false) {
      ref.read(analyticsTrackerProvider).track('photo_abort', {'step': _phase.name});
      _exit();
    }
  }

  void _exit() {
    _leaving = true;
    _clock?.cancel();
    unawaited(_closeCamera());
    if (mounted) context.go(Routes.app09Mission(_args.missionId));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gtOnPhoto;
    final warn = _remaining <= captureWarnBefore;
    final camera = _camera;
    final busy = _phase != _Phase.ready;
    final front = _phase == _Phase.frontCountdown;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmExit());
      },
      // Nền màn chụp luôn đậm: giờ, sóng, pin phải là chữ sáng
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: GtPageBackground.overlayStyleFor(Brightness.dark),
        child: Scaffold(
          backgroundColor: c.textPrimary,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // STT 4
              if (camera != null && camera.value.isInitialized)
                // Khung chụp bắt đầu dưới hàng nút để nút không nằm vắt qua mép ảnh
                Positioned.fill(
                  top: MediaQuery.paddingOf(context).top + GtSize.touchMin + GtSpace.s3 * 2,
                  child: Align(alignment: Alignment.topCenter, child: CameraPreview(camera)),
                )
              else
                const Center(child: GtLoadingDots()),
              // STT 6: ảnh camera sau vừa chụp, khi đang chụp camera trước
              if (front && _backPath != null)
                Positioned(
                  left: GtSpace.s6,
                  bottom: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(GtRadius.md),
                    child: Image.file(File(_backPath!), width: 72, height: 96, fit: BoxFit.cover),
                  ),
                ),
              // STT 7
              if (front)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Giờ tới camera trước!',
                        style: GtTextStyles.displayMd.copyWith(color: c.surfaceCard),
                      ),
                      Text(
                        '$_countdown',
                        style: GtTextStyles.displayLg.copyWith(color: c.surfaceCard, fontSize: 96),
                      ),
                    ],
                  ),
                ),
              if (_phase == _Phase.processing)
                ColoredBox(
                  color: c.surfaceScrim,
                  child: const Center(child: GtLoadingDots()),
                ),
              // Neo lên trên: Stack kéo giãn con hết màn hình, Row sẽ tự căn vào giữa
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(GtSpace.s3),
                    child: Row(
                      children: [
                        // STT 1
                        _RoundIcon(
                          icon: GtIconName.close,
                          label: 'Đóng',
                          onTap: () => unawaited(_confirmExit()),
                        ),
                        const Spacer(),
                        // STT 2: đổi màu cảnh báo khi còn dưới 30 giây
                        Semantics(
                          liveRegion: false,
                          label: 'Còn lại ${captureClockLabel(_remaining)}',
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: warn ? c.danger : _controlFill(c),
                              borderRadius: BorderRadius.circular(GtRadius.pill),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: GtSpace.s4,
                                vertical: GtSpace.s2,
                              ),
                              child: Text(
                                captureClockLabel(_remaining),
                                style: GtTextStyles.labelLg.copyWith(color: c.surfaceCard),
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        // STT 3: chỉ khi dùng camera sau
                        Opacity(
                          opacity: _phase == _Phase.ready ? 1 : 0,
                          child: _RoundIcon(
                            icon: GtIconName.flash,
                            label: _flashOn ? 'Tắt đèn flash' : 'Bật đèn flash',
                            active: _flashOn,
                            onTap: () => unawaited(_toggleFlash()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // STT 5
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: GtSpace.s6),
                    child: Semantics(
                      button: true,
                      label: 'Chụp ảnh',
                      child: GestureDetector(
                        onTap: busy ? null : () => unawaited(_shoot()),
                        child: Opacity(
                          opacity: busy ? 0.4 : 1,
                          child: Container(
                            width: 76,
                            height: 76,
                            padding: const EdgeInsets.all(GtSpace.s1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: c.surfaceCard, width: 4),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: c.action, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nền nút trên nền đậm của màn chụp: sáng hơn nền để thấy rõ hình nút.
Color _controlFill(GtColors c) => c.surfaceCard.withValues(alpha: 0.2);

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final GtIconName icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.gtOnPhoto;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: active ? c.warning : _controlFill(c),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: GtSize.touchMin,
            child: Center(child: GtIcon(icon, color: active ? c.textPrimary : c.surfaceCard)),
          ),
        ),
      ),
    );
  }
}
