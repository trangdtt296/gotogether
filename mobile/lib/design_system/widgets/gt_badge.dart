import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Tông màu trạng thái dùng chung cho Badge, Banner, Dialog.
enum GtTone { success, warning, danger, info, premium, neutral }

/// Bộ (nền nhạt, chữ/icon, nền đặc) theo tông.
({Color tint, Color text, Color solid}) gtToneColors(GtColors c, GtTone tone) => switch (tone) {
  GtTone.success => (tint: c.successTint, text: c.successText, solid: c.success),
  GtTone.warning => (tint: c.warningTint, text: c.warningText, solid: c.warning),
  GtTone.danger => (tint: c.dangerTint, text: c.dangerText, solid: c.danger),
  GtTone.info => (tint: c.infoTint, text: c.infoText, solid: c.info),
  GtTone.premium => (tint: c.premiumTint, text: c.premiumText, solid: c.premium),
  GtTone.neutral => (tint: c.surfaceSunken, text: c.textSecondary, solid: c.borderDefault),
};

/// Badge (design system · Badge): cao 24, bo radius-xs, chữ 12/700, nền *-tint, chữ *-text,
/// BẮT BUỘC có icon hoặc chấm – không bao giờ chỉ dùng màu. [solid] chỉ dùng khi badge nằm trên
/// ảnh (nền đặc, chữ text-on-accent).
class GtBadge extends StatelessWidget {
  const GtBadge({
    super.key,
    required this.label,
    required this.icon,
    this.tone = GtTone.neutral,
    this.solid = false,
  });

  final String label;
  final GtIconName icon;
  final GtTone tone;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final t = gtToneColors(c, tone);
    final fg = solid ? c.textOnAccent : t.text;
    return _BadgeShell(
      background: solid ? t.solid : t.tint,
      children: [
        GtIcon(icon, size: 14, color: fg),
        const SizedBox(width: GtSpace.s1),
        Text(label, style: GtTextStyles.overline.copyWith(letterSpacing: 0, color: fg)),
      ],
    );
  }
}

enum GtDifficulty {
  easy('Dễ', 1),
  medium('Vừa', 2),
  hard('Khó', 3);

  GtDifficulty(this.label, this.dots);

  final String label;

  /// Số chấm = số điểm (Dễ 1 · Vừa 2 · Khó 3).
  final int dots;
}

/// Badge độ khó: chấm (1 / 2 / 3) + chữ "Dễ / Vừa / Khó" (+ điểm nếu có). Cách duy nhất được phép
/// thể hiện độ khó – không bao giờ chỉ đổi màu thẻ.
class GtDifficultyBadge extends StatelessWidget {
  const GtDifficultyBadge({super.key, required this.difficulty, this.points, this.solid = false});

  final GtDifficulty difficulty;

  /// Chuỗi điểm hiển thị, vd "+3 điểm" (lấy từ dữ liệu, không ghi cứng).
  final String? points;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final (Color solidColor, Color text) = switch (difficulty) {
      GtDifficulty.easy => (c.diffEasy, c.diffEasyText),
      GtDifficulty.medium => (c.diffMedium, c.diffMediumText),
      GtDifficulty.hard => (c.diffHard, c.diffHardText),
    };
    final fg = solid ? c.textOnAccent : text;
    final tint = switch (difficulty) {
      GtDifficulty.easy => c.successTint,
      GtDifficulty.medium => c.warningTint,
      GtDifficulty.hard => c.actionTint,
    };
    final label = points == null ? difficulty.label : '${difficulty.label} · $points';
    return Semantics(
      label: 'Độ khó $label',
      child: ExcludeSemantics(
        child: _BadgeShell(
          background: solid ? solidColor : tint,
          children: [
            for (var i = 0; i < difficulty.dots; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
              ),
            const SizedBox(width: GtSpace.s1),
            Text(label, style: GtTextStyles.overline.copyWith(letterSpacing: 0, color: fg)),
          ],
        ),
      ),
    );
  }
}

/// Số đếm trên icon (tab Nhóm, Tôi, AppBar): tròn 18, nền action-strong, chữ 11px, tối đa "9+".
class GtCountBadge extends StatelessWidget {
  const GtCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final c = context.gt;
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: c.actionStrong,
        borderRadius: BorderRadius.circular(GtRadius.pill),
      ),
      // Center co theo nội dung (widthFactor/heightFactor 1) để không giãn theo cha
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          count > 9 ? '9+' : '$count',
          style: GtTextStyles.overline.copyWith(fontSize: 11, height: 1, color: c.textOnBrand),
        ),
      ),
    );
  }
}

/// Chip lọc: cao 36 (vùng chạm 44), bo pill; chọn = nền brand-ink, chữ text-on-inverse.
class GtFilterChip extends StatelessWidget {
  const GtFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onSelected == null ? null : () => onSelected!(!selected),
        borderRadius: BorderRadius.circular(GtRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AnimatedContainer(
            duration: GtDurations.micro,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
            decoration: BoxDecoration(
              color: selected ? c.surfaceInverse : c.surfaceCard,
              borderRadius: BorderRadius.circular(GtRadius.pill),
              border: Border.all(color: selected ? c.surfaceInverse : c.borderStrong),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: GtTextStyles.bodySm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? c.textOnInverse : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeShell extends StatelessWidget {
  const _BadgeShell({required this.background, required this.children});

  final Color background;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(GtRadius.xs),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
