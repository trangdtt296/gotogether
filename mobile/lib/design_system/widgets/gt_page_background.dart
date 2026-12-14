import 'package:flutter/services.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Nền chung của mọi màn hình: nền kem và hai quầng màu nhạt ở góc trên trái, góc dưới phải (như
/// trang đăng nhập Web admin). Scaffold và AppBar trong suốt để nền này hiện ra.
class GtPageBackground extends StatelessWidget {
  const GtPageBackground({super.key, required this.child});

  final Widget child;

  /// Giờ, wifi, pin trên thanh trạng thái: chữ tối trên nền sáng và ngược lại. Phải đặt tay vì
  /// AppBar trong suốt khiến Flutter đoán nhầm là nền tối.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) =>
      (brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(statusBarColor: Colors.transparent);

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    // Cho màn không có AppBar (Trang chủ, giới thiệu…)
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyleFor(Theme.of(context).brightness),
      child: _background(c),
    );
  }

  Widget _background(GtColors c) {
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surfacePage),
      child: DecoratedBox(
        decoration: _glow(const Alignment(-0.8, -0.95), c.actionTint),
        child: DecoratedBox(
          decoration: _glow(const Alignment(0.9, 0.9), c.warningTint),
          child: child,
        ),
      ),
    );
  }

  static BoxDecoration _glow(Alignment center, Color color) => BoxDecoration(
    gradient: RadialGradient(
      center: center,
      radius: 1.1,
      colors: [color, color.withValues(alpha: 0)],
    ),
  );
}

/// Đặt nền riêng cho từng trang để lúc chuyển màn không nhìn xuyên sang trang trước; hiệu ứng
/// chuyển vẫn theo mặc định của từng hệ điều hành.
class GtPageTransitionsTheme extends PageTransitionsTheme {
  const GtPageTransitionsTheme();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => super.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    GtPageBackground(child: child),
  );
}
