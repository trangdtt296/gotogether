import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/presentation/widgets/stamp_badge.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:material_ui/material_ui.dart';

/// Ảnh chia sẻ 9x16 (APP-20 A1, APP-23 A2): ảnh kép, con tem, tên nhiệm vụ, logo; không tên
/// thành viên.
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.photo,
    required this.title,
    required this.difficulty,
    required this.city,
    required this.dateLabel,
    this.icon,
  });

  final ImageProvider photo;
  final String title;
  final PassportDifficulty difficulty;
  final String city;
  final String dateLabel;
  final StampIcon? icon;

  // Màu theo bộ giao diện đang chọn (APP-42 BR-14)
  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return SizedBox(
      width: 360,
      height: 640,
      child: ColoredBox(
        color: c.surfacePage,
        child: Padding(
          padding: const EdgeInsets.all(GtSpace.s6),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(GtRadius.xl),
                        child: Image(
                          image: photo,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(color: c.surfaceSunken),
                        ),
                      ),
                    ),
                    Positioned(
                      right: GtSpace.s2,
                      bottom: GtSpace.s2,
                      child: StampBadge(
                        difficulty: difficulty,
                        city: city,
                        dateLabel: dateLabel,
                        icon: icon,
                        size: 112,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GtSpace.s4),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: GtSpace.s3),
              const GtLogo(),
            ],
          ),
        ),
      ),
    );
  }
}
