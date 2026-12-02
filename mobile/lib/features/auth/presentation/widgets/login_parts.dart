import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:material_ui/material_ui.dart';

/// Đầu màn hình APP-03: logo (STT 1), tiêu đề (STT 2), mô tả (STT 3).
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo con tem nghiêng nhẹ như wireframe
        Transform.rotate(
          angle: -6 * math.pi / 180,
          child: const GtLogo(size: 56, showWordmark: false),
        ),
        const SizedBox(height: GtSpace.s5),
        Semantics(
          header: true,
          child: Text('Chào bạn!', style: GtTextStyles.displayXl.copyWith(color: c.textPrimary)),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Đăng nhập để cùng nhóm đi chơi.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Phân cách "hoặc" (STT 10).
class LoginOrDivider extends StatelessWidget {
  const LoginOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final line = Expanded(child: Container(height: 1.5, color: c.borderDefault));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
          child: Text('hoặc', style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
        ),
        line,
      ],
    );
  }
}

/// Nút "Tiếp tục với Apple" / "Tiếp tục với Google" (STT 11), xếp dọc, rộng hết hàng. Apple chỉ
/// trên iOS (BR-14) và đứng trên Google theo Human Interface Guidelines. Đang xử lý thì khóa cả
/// hai (BR-11).
class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({
    super.key,
    required this.showApple,
    required this.inProgress,
    required this.enabled,
    required this.onPressed,
  });

  final bool showApple;
  final SocialProvider? inProgress;
  final bool enabled;
  final ValueChanged<SocialProvider> onPressed;

  @override
  Widget build(BuildContext context) {
    Widget button(SocialProvider p) => SocialSignInButton(
      provider: p,
      isLoading: inProgress == p,
      onPressed: enabled ? () => onPressed(p) : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showApple) ...[button(SocialProvider.apple), const SizedBox(height: GtSpace.s3)],
        button(SocialProvider.google),
      ],
    );
  }
}

/// Nút đăng nhập bằng tài khoản bên thứ ba theo chuẩn thương hiệu: nền trắng, viền mảnh, logo
/// chính hãng của Google (4 màu) / Apple (đen) sát bên trái nhãn, cả cụm căn giữa. Đang xử lý thì
/// spinner thay logo, giữ nguyên nhãn và bề rộng.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    super.key,
    required this.provider,
    required this.onPressed,
    this.isLoading = false,
  });

  final SocialProvider provider;
  final VoidCallback? onPressed;
  final bool isLoading;

  static const double _logoSize = GtSize.iconSm;

  String get _logoAsset => switch (provider) {
    SocialProvider.google => 'assets/auth/google-g.svg',
    SocialProvider.apple => 'assets/auth/apple-logo.svg',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final radius = BorderRadius.circular(GtRadius.lg);
    final label = 'Tiếp tục với ${provider.label}';
    final leading = isLoading
        ? SizedBox.square(
            dimension: _logoSize,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: c.textPrimary),
          )
        : SvgPicture.asset(_logoAsset, width: _logoSize, height: _logoSize);

    return Semantics(
      button: true,
      enabled: onPressed != null && !isLoading,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null && !isLoading ? GtOpacity.disabled : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: radius, boxShadow: context.gtShadows.card),
          child: Material(
            color: c.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: c.borderDefault),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              child: SizedBox(
                height: GtSize.controlLg,
                // Logo sát chữ, cả cụm căn giữa nút
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: GtSpace.s5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      leading,
                      const SizedBox(width: GtSpace.s3),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Chưa có tài khoản? Đăng ký ngay" (STT 12): bấm cả dòng đều mở APP-49 (AC-07).
class RegisterLink extends StatelessWidget {
  const RegisterLink({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GtRadius.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GtSize.touchMin),
          child: Center(
            child: Text.rich(
              TextSpan(
                text: 'Chưa có tài khoản? ',
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                children: [
                  TextSpan(
                    text: 'Đăng ký ngay',
                    style: GtTextStyles.labelMd.copyWith(color: c.actionText),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

/// Toast đầu màn hình, tự ẩn sau 3 giây (STT 14: MSG-01-04, MSG-03-14, MSG-50-03).
class LoginTopToast extends StatelessWidget {
  const LoginTopToast({super.key, required this.message, required this.tone});

  final String message;
  final GtTone tone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: GtBanner(message: message, tone: tone),
    );
  }
}
