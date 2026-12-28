/// Con tem của nhiệm vụ (APP-20 BR-01): con dấu theo độ khó như hộ chiếu (APP-22 STT 5) trên nền
/// giấy, có tên thành phố và ngày hoàn thành.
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
    this.icon,
    this.size = 160,
  });

  final PassportDifficulty difficulty;
  final String city;
  final String dateLabel;
  final StampIcon? icon;
  final double size;

  @override
  Widget build(BuildContext context) => StampMark(
    difficulty: difficulty,
    size: size,
    kind: PassportCell.stamped,
    icon: icon,
    city: city,
    caption: dateLabel,
    background: context.gt.surfaceCard,
  );
}
