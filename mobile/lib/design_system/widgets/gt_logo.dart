import 'package:flutter_svg/flutter_svg.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

enum GtLogoTone {
  /// Theo theme: nền sáng dùng tem đủ màu, nền tối dùng bản dark.
  auto,

  /// Một mực – in, watermark trên ảnh.
  mono,
}

/// Logo GoTogether: con tem + wordmark Nunito 900 ("Go" màu action, "Together" màu text-primary).
/// Nhỏ nhất 24px; dưới 32px chỉ dùng con tem (design system · Logo).
class GtLogo extends StatelessWidget {
  const GtLogo({super.key, this.size = 40, this.showWordmark = true, this.tone = GtLogoTone.auto})
    : assert(size >= 24, 'Logo nhỏ nhất 24px');

  /// Chiều cao con tem.
  final double size;
  final bool showWordmark;
  final GtLogoTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final asset = switch (tone) {
      GtLogoTone.mono => GtLogoAssets.gotogetherMarkMono,
      GtLogoTone.auto when dark => GtLogoAssets.gotogetherMarkDark,
      GtLogoTone.auto => GtLogoAssets.gotogetherMark,
    };
    final mark = SvgPicture.asset(asset, width: size, height: size, excludeFromSemantics: true);
    final withText = showWordmark && size >= 32;
    return Semantics(
      label: 'GoTogether',
      image: true,
      child: ExcludeSemantics(
        child: withText
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  mark,
                  const SizedBox(width: GtSpace.s3),
                  _Wordmark(fontSize: size * 0.55),
                ],
              )
            : mark,
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = GtTextStyles.displayXl.copyWith(fontSize: fontSize, height: 1.3);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Go',
            style: TextStyle(color: c.brandCoral),
          ),
          TextSpan(
            text: 'Together',
            style: TextStyle(color: dark ? c.brandCream : c.textPrimary),
          ),
        ],
      ),
      style: style,
    );
  }
}
