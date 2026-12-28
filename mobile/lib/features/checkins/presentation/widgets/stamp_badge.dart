/// Con tem của nhiệm vụ (APP-20 BR-01): hình và màu theo độ khó như hộ chiếu (APP-22 STT 5), kèm
/// tên thành phố và ngày hoàn thành.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:material_ui/material_ui.dart';

class StampBadge extends StatelessWidget {
  const StampBadge({
    super.key,
    required this.difficulty,
    required this.city,
    required this.dateLabel,
    this.size = 160,
  });

  final PassportDifficulty difficulty;
  final String city;
  final String dateLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final k = size / 160;
    final (icon, color) = switch (difficulty) {
      PassportDifficulty.easy => (GtIconName.pin, c.diffEasyText),
      PassportDifficulty.medium => (GtIconName.camera, c.diffMediumText),
      PassportDifficulty.hard => (GtIconName.star, c.diffHardText),
    };
    // Chữ là một phần của hình tem: không phóng theo cỡ chữ hệ thống để không đè lên viền
    return MediaQuery.withNoTextScaling(
      child: StampMark(
        difficulty: difficulty,
        size: size,
        kind: PassportCell.stamped,
        background: c.surfaceCard,
        strokeWidth: 5 * k,
        child: SizedBox(
          width: size * 0.66,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GtIcon(icon, size: 40 * k, color: color),
              SizedBox(height: 6 * k),
              Text(
                city.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.labelMd.copyWith(fontSize: 13 * k, color: color),
              ),
              Text(
                dateLabel,
                maxLines: 1,
                style: GtTextStyles.labelMd.copyWith(fontSize: 11 * k, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
