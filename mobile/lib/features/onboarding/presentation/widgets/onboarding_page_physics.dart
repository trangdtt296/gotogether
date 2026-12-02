import 'package:material_ui/material_ui.dart';

/// Trang đang đứng trước khi người dùng kéo; màn hình cập nhật khi trang dừng hẳn.
class OnboardingPageAnchor {
  int page = 0;
}

/// Vật lý trượt trang APP-02.
///
/// BR-03: trang trượt theo ngón tay; kéo quá 1/5 bề rộng thì chuyển trang, chưa đủ thì bật về.
/// BR-04: không vòng lại; ở 2 đầu chỉ nảy nhẹ (cha là BouncingScrollPhysics).
class OnboardingPagePhysics extends ScrollPhysics {
  const OnboardingPagePhysics({required this.anchor, super.parent});

  final OnboardingPageAnchor anchor;

  /// BR-03: ngưỡng 1/5 bề rộng màn hình.
  static const double threshold = 0.2;

  @override
  OnboardingPagePhysics applyTo(ScrollPhysics? ancestor) =>
      OnboardingPagePhysics(anchor: anchor, parent: buildParent(ancestor));

  double _targetPixels(ScrollMetrics position, double velocity) {
    final width = position.viewportDimension;
    final lastPage = (position.maxScrollExtent / width).round();
    final delta = position.pixels / width - anchor.page;
    var target = anchor.page;
    if (velocity.abs() > minFlingVelocity) {
      // Vuốt nhanh: theo hướng vuốt, mỗi lần tối đa 1 trang.
      if (velocity > 0 && delta > 0) target = anchor.page + 1;
      if (velocity < 0 && delta < 0) target = anchor.page - 1;
    } else if (delta >= threshold) {
      target = anchor.page + 1;
    } else if (delta <= -threshold) {
      target = anchor.page - 1;
    }
    return target.clamp(0, lastPage) * width;
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    // Đang kéo quá đầu / cuối: để BouncingScrollPhysics đưa về (BR-04).
    if (position.outOfRange) return super.createBallisticSimulation(position, velocity);
    final target = _targetPixels(position, velocity);
    final tolerance = toleranceFor(position);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}
