import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Khối chờ tải (design system · Skeleton): nền surface-sunken, bo đúng bo góc nội dung thật,
/// nhịp 1200ms biên độ opacity-skeleton; đứng yên khi giảm chuyển động. Giữ đúng kích thước nội
/// dung thật để layout không nhảy; danh sách ≥ 3 khối. Không dùng spinner toàn màn hình.
class GtSkeleton extends StatefulWidget {
  const GtSkeleton({required this.height, super.key, this.width, this.radius = GtRadius.xs});

  /// Dòng chữ giả: cao theo line-height của kiểu chữ.
  const GtSkeleton.text({super.key, this.width, this.height = 16}) : radius = GtRadius.stamp * 2;

  final double? width;
  final double height;
  final double radius;

  @override
  State<GtSkeleton> createState() => _GtSkeletonState();
}

class _GtSkeletonState extends State<GtSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.gtReduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: context.gt.surfaceSunken,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    );
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween<double>(
          begin: 1,
          end: GtOpacity.skeleton,
        ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: box,
      ),
    );
  }
}

/// Danh sách skeleton dạng GtListTile (avatar + 2 dòng), mặc định 3 hàng.
class GtSkeletonList extends StatelessWidget {
  const GtSkeletonList({super.key, this.count = 3, this.semanticLabel = 'Đang tải'});

  final int count;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s3),
              child: Row(
                children: [
                  GtSkeleton(width: GtSize.avatar, height: GtSize.avatar, radius: GtRadius.pill),
                  SizedBox(width: GtSpace.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GtSkeleton.text(width: 180),
                        SizedBox(height: GtSpace.s2),
                        GtSkeleton.text(width: 120, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
