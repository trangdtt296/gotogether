import 'package:google_fonts/google_fonts.dart';
import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Chữ: Nunito (tiêu đề, nút, nội dung); Be Vietnam Pro dự phòng.
abstract final class GtTypography {
  static TextTheme textTheme() {
    final base = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: GtColors.ink,
      displayColor: GtColors.ink,
    );
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
      titleLarge: base.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w900),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      labelLarge: base.labelLarge?.copyWith(fontSize: 19, fontWeight: FontWeight.w900),
    );
  }

  static const buttonText = TextStyle(fontSize: 19, fontWeight: FontWeight.w900, height: 1);
}
