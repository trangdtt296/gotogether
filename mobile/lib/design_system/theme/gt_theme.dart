import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_page_background.dart';
import 'package:material_ui/material_ui.dart';

/// Đọc token theo theme đang dùng. Ngoài GtTheme (vd test bọc MaterialApp trơn) thì dùng bản sáng.
extension GtThemeContext on BuildContext {
  GtColors get gt => Theme.of(this).extension<GtColors>() ?? GtColors.light;

  GtShadows get gtShadows => Theme.of(this).extension<GtShadows>() ?? GtShadows.light;

  /// Màu cho lớp phủ trên ảnh, máy ảnh và nền bản đồ: nền không đổi theo bộ nên bộ tối vẫn dùng màu bản sáng
  /// (chữ `surfaceCard` là trắng).
  GtColors get gtOnPhoto => Theme.of(this).brightness == Brightness.dark ? GtColors.light : gt;

  /// Màu ghim và vòng bán kính trên bản đồ: ảnh bản đồ luôn sáng nên bộ tối dùng màu đậm của chính bộ đó.
  Color get gtMapPin =>
      Theme.of(this).brightness == Brightness.dark ? gt.surfaceInverse : gt.action;

  /// Người dùng bật "giảm chuyển động": bỏ nảy, rung, nhịp đập, hiệu ứng tem (design system · Motion).
  bool get gtReduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

/// ThemeData sáng (giấy kem) và tối, dựng hoàn toàn từ token sinh tự động (gt_tokens.g.dart).
abstract final class GtTheme {
  /// Bộ giao diện người dùng chọn (APP-42 BR-14); bộ nền tối thì cả thanh trạng thái, logo theo bản tối.
  static ThemeData of(GtDesign design) => _build(design.colors, design.shadows, design.brightness);

  static ThemeData light() => of(GtDesign.sunset);

  static ThemeData dark() => _build(GtColors.dark, GtShadows.dark, Brightness.dark);

  static ThemeData _build(GtColors c, GtShadows shadows, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.action,
      onPrimary: c.textOnBrand,
      secondary: c.accent,
      onSecondary: c.textOnAccent,
      tertiary: c.info,
      onTertiary: c.textOnAccent,
      error: c.dangerText,
      onError: c.textOnBrand,
      surface: c.surfacePage,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.surfaceCard,
      surfaceContainerHighest: c.surfaceSunken,
      outline: c.borderStrong,
      outlineVariant: c.borderHairline,
      inverseSurface: c.surfaceInverse,
      onInverseSurface: c.textOnInverse,
      scrim: c.surfaceScrim,
      shadow: c.brandInk,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [c, shadows],
      fontFamily: GtFonts.body,
      // Nền gradient nằm ở từng trang (GtPageBackground), Scaffold và AppBar để trong suốt
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: const GtPageTransitionsTheme(),
      textTheme: _textTheme(c),
      // Tắt ripple tím mặc định; nhấn dùng action-pressed nhạt (design system · Flutter)
      splashColor: c.actionPressed.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
      // App cảm ứng: không tô nền khi rê chuột / giữ focus (iOS Simulator dùng chuột)
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      dividerTheme: DividerThemeData(color: c.borderHairline, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        systemOverlayStyle: GtPageBackground.overlayStyleFor(brightness),
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: GtSize.appbar,
        titleTextStyle: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.textPrimary,
        unselectedLabelColor: c.textSecondary,
        labelStyle: GtTextStyles.labelMd.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
        unselectedLabelStyle: GtTextStyles.labelMd.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
        indicator: UnderlineTabIndicator(borderSide: BorderSide(color: c.action, width: 3)),
        dividerColor: c.borderHairline,
        tabAlignment: TabAlignment.start,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceCard,
        modalBackgroundColor: c.surfaceCard,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.action,
        linearTrackColor: c.surfaceSunken,
        circularTrackColor: c.surfaceSunken,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.surfaceInverse,
          borderRadius: BorderRadius.circular(GtRadius.xs),
        ),
        textStyle: GtTextStyles.caption.copyWith(color: c.textOnInverse),
      ),
    );
  }

  /// Ánh xạ kiểu chữ của hệ vào TextTheme để widget Material mặc định cũng đúng font.
  static TextTheme _textTheme(GtColors c) {
    TextStyle s(TextStyle base) => base.copyWith(color: c.textPrimary);
    return TextTheme(
      displayLarge: s(GtTextStyles.numeralXl),
      displayMedium: s(GtTextStyles.displayXl),
      displaySmall: s(GtTextStyles.displayLg),
      headlineLarge: s(GtTextStyles.displayLg),
      headlineMedium: s(GtTextStyles.displayMd),
      headlineSmall: s(GtTextStyles.displaySm),
      titleLarge: s(GtTextStyles.displayMd),
      titleMedium: s(GtTextStyles.displaySm),
      titleSmall: s(GtTextStyles.labelMd),
      bodyLarge: s(GtTextStyles.bodyLg),
      bodyMedium: s(GtTextStyles.bodyMd),
      bodySmall: s(GtTextStyles.bodySm).copyWith(color: c.textSecondary),
      labelLarge: s(GtTextStyles.labelLg),
      labelMedium: s(GtTextStyles.caption),
      labelSmall: s(GtTextStyles.overline),
    );
  }
}
