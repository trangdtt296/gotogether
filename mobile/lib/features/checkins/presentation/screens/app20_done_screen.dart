/// APP-20 Hoàn thành nhiệm vụ – docs/srs/APP-20.md
///
/// Chưa làm: thẻ voucher (nhà tài trợ làm sau, quyết định 04/12/2026) và tem hiếm của nhiệm vụ bí
/// mật (QĐ-65). Bấm thẻ ảnh kép mở APP-23.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/presentation/widgets/share_card.dart';
import 'package:gotogether/features/checkins/presentation/widgets/stamp_badge.dart';
import 'package:gotogether/features/missions/presentation/controllers/app09_mission_controller.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app22_passport_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_picture.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// NFR riêng: hiệu ứng không quá 2 giây.
const _effectDuration = Duration(milliseconds: 1500);

class App20DoneScreen extends ConsumerStatefulWidget {
  const App20DoneScreen({super.key, required this.missionId, required this.args});

  final int missionId;
  final App20Args args;

  @override
  ConsumerState<App20DoneScreen> createState() => _App20DoneScreenState();
}

class _App20DoneScreenState extends ConsumerState<App20DoneScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _effect = AnimationController(
    vsync: this,
    duration: _effectDuration,
  );
  final GlobalKey _shareKey = GlobalKey();
  bool _sharing = false;
  bool _effectStarted = false;

  @override
  void initState() {
    super.initState();
    // AC-01 mục 9: rung nhẹ lúc con tem chạm xuống
    Future<void>.delayed(_effectDuration * 0.45, () {
      if (mounted) unawaited(HapticFeedback.mediumImpact());
    });
    // mission_complete_view
    ref.read(analyticsTrackerProvider).track('mission_complete_view', {
      'points': widget.args.result.points,
      'hasVoucher': false,
      'secret': false,
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_effectStarted) return;
    _effectStarted = true;
    // Máy bật "Giảm chuyển động": hiện luôn con tem, không pháo giấy
    if (context.gtReduceMotion) {
      _effect.value = 1;
    } else {
      _effect.forward();
    }
  }

  @override
  void dispose() {
    _effect.dispose();
    // BR-03: màn chỉ hiện 1 lần, xóa ảnh tạm
    unawaited(File(widget.args.photo.path).delete().catchError((Object _) => File('')));
    super.dispose();
  }

  // AC-04, BR-04
  void _home() => context.go(Routes.app07Home);

  // AC-02: mở hộ chiếu ở thành phố của nhiệm vụ vừa làm
  void _passport() {
    final cityId = ref.read(app09MissionProvider(widget.missionId)).value?.cityId;
    if (cityId != null) ref.read(passportSelectionProvider.notifier).showCity(cityId);
    context.go(Routes.app22Passport);
  }

  // AC-01, A1, BR-02, BR-05: tạo ảnh chia sẻ rồi mở bảng chia sẻ, không hỏi thêm ai
  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      await precacheStampPicture(
        context,
        ref.read(app09MissionProvider(widget.missionId)).value?.stampIcon,
      );
      if (!mounted) return;
      final boundary = _shareKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final file = File(
        '${Directory.systemTemp.path}/gotogether_share_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());
      final result = await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
      );
      ref.read(analyticsTrackerProvider).track('complete_share', {
        'app': result.raw.isEmpty ? null : result.raw,
      });
      unawaited(file.delete().catchError((Object _) => file));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final result = widget.args.result;
    final mission = ref.watch(app09MissionProvider(widget.missionId)).value;
    final groupName = mission?.group?.name ?? '';
    final title = mission?.title ?? '';
    final city = mission?.cityName ?? '';
    final date = stampDateLabel(result.completedAt);
    // Chưa đọc được nhiệm vụ thì dùng tem tròn
    final difficulty = switch (mission?.difficulty) {
      GtDifficulty.medium => PassportDifficulty.medium,
      GtDifficulty.hard => PassportDifficulty.hard,
      GtDifficulty.easy || null => PassportDifficulty.easy,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(); // BR-04
      },
      child: Scaffold(
        backgroundColor: c.surfaceApp,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // NFR: chạm màn hình để bỏ qua hiệu ứng
          onTap: () {
            if (_effect.isAnimating) _effect.value = 1;
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ảnh chia sẻ dựng ngoài màn hình (BR-02: chỉ ảnh kép, không tên thành viên)
              Positioned(
                left: -4000,
                top: 0,
                child: RepaintBoundary(
                  key: _shareKey,
                  child: ShareCard(
                    photo: FileImage(File(widget.args.photo.path)),
                    title: title,
                    difficulty: difficulty,
                    city: city,
                    dateLabel: date,
                    icon: mission?.stampIcon,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: GtSpace.s6),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              const SizedBox(height: GtSpace.s10),
                              SizedBox(
                                height: 200,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: AnimatedBuilder(
                                          animation: _effect,
                                          builder: (_, _) => CustomPaint(
                                            painter: _ConfettiPainter(_effect.value, [
                                              c.action,
                                              c.accent,
                                              c.success,
                                              c.info,
                                            ]),
                                          ),
                                        ),
                                      ),
                                    ),
                                    AnimatedBuilder(
                                      animation: _effect,
                                      builder: (_, child) {
                                        // đóng tem: 2.4 lần thu về 1 lần ở nửa đầu hiệu ứng
                                        final t = Curves.easeIn.transform(
                                          (_effect.value / 0.45).clamp(0, 1),
                                        );
                                        return Opacity(
                                          opacity: t,
                                          child: Transform.scale(
                                            scale: 2.4 - 1.4 * t,
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: Semantics(
                                        label: 'Con tem $city, $date',
                                        child: StampBadge(
                                          difficulty: difficulty,
                                          city: city,
                                          dateLabel: date,
                                          icon: mission?.stampIcon,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: GtSpace.s4),
                              Text(
                                'Hoàn thành!',
                                textAlign: TextAlign.center,
                                style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
                              ),
                              const SizedBox(height: GtSpace.s1),
                              Text.rich(
                                TextSpan(
                                  style: GtTextStyles.labelMd.copyWith(color: c.textSecondary),
                                  children: [
                                    TextSpan(text: '+${result.points} điểm cho '),
                                    TextSpan(
                                      text: groupName,
                                      style: TextStyle(color: c.textPrimary),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: GtSpace.s6),
                              // Bấm thẻ ảnh kép mở chi tiết tem (APP-23)
                              _PhotoCard(
                                photoPath: widget.args.photo.path,
                                title: title,
                                groupLine: completionGroupLine(groupName),
                                onTap: () => context.push(
                                  Routes.app23Stamp(widget.missionId),
                                  extra: 'done',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: GtSpace.s2, top: GtSpace.s3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // STT 5, 6: xếp dọc, rộng hết màn hình để không cắt chữ khi màn hẹp
                            // hoặc chữ hệ thống lớn (khác wireframe: wireframe đặt ngang hàng)
                            GtButton(
                              label: 'Chia sẻ',
                              icon: GtIconName.share,
                              isLoading: _sharing,
                              onPressed: _share,
                            ),
                            const SizedBox(height: GtSpace.s3),
                            GtButton.secondary(label: 'Xem hộ chiếu', onPressed: _passport),
                            const SizedBox(height: GtSpace.s2),
                            GtButton.ghost(label: 'Về trang chủ', onPressed: _home),
                          ],
                        ),
                      ),
                    ],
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

/// Thẻ ảnh kép (BR-06): ảnh, tên nhiệm vụ, dòng nhóm; không hàng avatar.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photoPath,
    required this.title,
    required this.groupLine,
    required this.onTap,
  });

  final String photoPath;
  final String title;
  final String groupLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      label: 'Xem chi tiết tem. $title. $groupLine',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: c.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GtRadius.lg),
          side: BorderSide(color: c.borderDefault, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(GtSpace.s3),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(GtRadius.sm),
                  child: Image.file(
                    File(photoPath),
                    width: 68,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        SizedBox(width: 68, height: 88, child: ColoredBox(color: c.surfaceSunken)),
                  ),
                ),
                const SizedBox(width: GtSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
                      const SizedBox(height: GtSpace.s1),
                      Text(groupLine, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: GtSpace.s2),
                GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pháo giấy rơi trong lúc [t] chạy 0..1.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.colors);

  final double t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    for (var i = 0; i < 28; i++) {
      final seed = math.Random(i);
      final x = seed.nextDouble() * size.width;
      final delay = seed.nextDouble() * 0.3;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p == 0) continue;
      final y = -20 + p * (size.height + 40) * (0.6 + seed.nextDouble() * 0.5);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(seed.nextDouble() * math.pi + p * 6);
      final paint = Paint()..color = colors[i % colors.length].withValues(alpha: 1 - p * 0.6);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -8, 10, 16), const Radius.circular(3)),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
