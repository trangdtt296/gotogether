import 'package:flutter/material.dart';

import '../tokens/gt_colors.dart';
import '../tokens/gt_radius.dart';
import '../tokens/gt_typography.dart';

abstract final class GtTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: GtColors.red,
      primary: GtColors.red,
      onPrimary: Colors.white,
      surface: GtColors.cream,
      onSurface: GtColors.ink,
      error: GtColors.redText,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: GtColors.cream,
      textTheme: GtTypography.textTheme(),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GtColors.paper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GtRadius.input),
          borderSide: const BorderSide(color: GtColors.line, width: 2),
        ),
      ),
    );
  }
}
