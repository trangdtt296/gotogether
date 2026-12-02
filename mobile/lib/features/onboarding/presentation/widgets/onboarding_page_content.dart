import 'package:flutter_svg/flutter_svg.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:material_ui/material_ui.dart';

/// Một trang APP-02: hình minh họa (STT 2), tiêu đề (STT 3), mô tả (STT 4).
class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({super.key, required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                // Khung ảnh 327×356 như wireframe; co lại trên máy thấp.
                aspectRatio: 327 / 356,
                child: _Illustration(page: page),
              ),
            ),
          ),
          const SizedBox(height: GtSpace.s6),
          // NFR riêng: trình đọc màn hình đọc tiêu đề trước, rồi mô tả.
          Semantics(
            header: true,
            child: Text(
              page.title,
              maxLines: 2, // BR-08
              overflow: TextOverflow.visible,
              style: GtTextStyles.displayLg.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: GtSpace.s2),
          // Mô tả: tối đa 3 dòng ở cỡ chữ mặc định; chữ hệ thống lớn thì được xuống dòng thêm,
          // không cắt chữ (Mô tả thành phần STT 4) nên không đặt maxLines.
          Text(page.description, style: GtTextStyles.bodyLg.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: page.illustrationLabel,
      excludeSemantics: true,
      child: SvgPicture.asset(
        page.illustration,
        // E2: ảnh lỗi thì hiện khung nền nhạt, phần còn lại vẫn hoạt động.
        errorBuilder: (context, error, stackTrace) => const OnboardingIllustrationFallback(),
      ),
    );
  }
}

/// Khung thay ảnh khi ảnh minh họa không hiển thị được (luồng E2).
class OnboardingIllustrationFallback extends StatelessWidget {
  const OnboardingIllustrationFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.gt.surfaceSunken,
        borderRadius: BorderRadius.circular(GtRadius.xl),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Chỉ báo trang (STT 5): 3 chấm, chấm đang chọn dài 28px màu action. Chỉ hiển thị, không bấm.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({super.key, required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final duration = context.gtReduceMotion ? Duration.zero : GtDurations.base;
    return Semantics(
      label: 'Trang ${current + 1} trên $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: GtSpace.s2),
            AnimatedContainer(
              duration: duration,
              curve: GtEasing.standard,
              width: i == current ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == current ? c.action : c.borderStrong,
                borderRadius: BorderRadius.circular(GtRadius.pill),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
