import 'dart:async';

import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Toast đầu màn hình (design system · Toast), tự ẩn sau [duration].
///
/// Toast mới nằm trên cùng và đẩy toast cũ xuống; hiện tối đa [GtToasts.maxVisible] toast, quá thì
/// bỏ toast cũ nhất. Không cần `BuildContext`: gọi được trước `context.go(...)` để toast còn hiện ở
/// màn hình đích (vd MSG-03-14, MSG-52-08). Toast vẽ ở [GtToastStack] (app đặt một lần, dưới banner
/// chung), nên không che banner lỗi.
void showGtToast(
  String message, {
  GtTone tone = GtTone.success,
  GtIconName? icon,
  Duration duration = const Duration(seconds: 3),
}) => GtToasts.instance.show(message, tone: tone, icon: icon, duration: duration);

/// Một toast đang hiện.
@immutable
class GtToastData {
  const GtToastData({required this.id, required this.message, required this.tone, this.icon});

  final int id;
  final String message;
  final GtTone tone;
  final GtIconName? icon;
}

/// Danh sách toast đang hiện, mới nhất đứng đầu. Dùng qua [showGtToast]; test có thể đọc [value].
class GtToasts extends ValueNotifier<List<GtToastData>> {
  GtToasts._() : super(const []);

  static final instance = GtToasts._();

  static const maxVisible = 3;

  final _timers = <int, Timer>{};
  int _nextId = 0;

  void show(
    String message, {
    GtTone tone = GtTone.success,
    GtIconName? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    final toast = GtToastData(id: _nextId++, message: message, tone: tone, icon: icon);
    final next = [toast, ...value];
    for (final dropped in next.skip(maxVisible)) {
      _timers.remove(dropped.id)?.cancel();
    }
    value = next.take(maxVisible).toList();
    _timers[toast.id] = Timer(duration, () => hide(toast.id));
  }

  void hide(int id) {
    _timers.remove(id)?.cancel();
    value = [
      for (final t in value)
        if (t.id != id) t,
    ];
  }

  /// Ẩn mọi toast (vd đăng xuất, test).
  void clear() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    value = const [];
  }
}

/// Vùng hiện toast: các toast xếp dọc, toast mới trên cùng; thêm / bớt toast thì phần dưới trượt
/// theo (tắt hiệu ứng nếu bật giảm chuyển động). Không có toast thì không chiếm chỗ.
class GtToastStack extends StatelessWidget {
  const GtToastStack({super.key});

  @override
  Widget build(BuildContext context) {
    final duration = context.gtReduceMotion ? Duration.zero : GtDurations.base;
    return ValueListenableBuilder<List<GtToastData>>(
      valueListenable: GtToasts.instance,
      builder: (context, toasts, _) => AnimatedSize(
        duration: duration,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in toasts)
              Padding(
                key: ValueKey(t.id),
                padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s2, GtSpace.s4, 0),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: duration,
                  builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
                  child: Material(
                    type: MaterialType.transparency,
                    child: GtBanner(message: t.message, tone: t.tone, icon: t.icon),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
