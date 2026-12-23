import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:material_ui/material_ui.dart';

/// STT 4: hàng ngang ảnh đính kèm; đủ 3 ảnh thì ẩn ô "Thêm ảnh" (A1).
class SupportPhotoRow extends StatelessWidget {
  const SupportPhotoRow({
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    this.errorText,
    super.key,
  });

  final List<SupportPhoto> photos;
  final String? errorText;

  /// `null` = vô hiệu (đang gửi).
  final VoidCallback? onAdd;
  final ValueChanged<SupportPhoto>? onRemove;

  static const double _tile = 96;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return Opacity(
      opacity: onAdd == null ? GtOpacity.disabled : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GtFieldLabel('Đính kèm ảnh (tối đa $supportMaxPhotos)'),
          const SizedBox(height: GtSpace.s2),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, photo) in photos.indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: GtSpace.s2),
                    child: _PhotoTile(
                      photo: photo,
                      number: i + 1,
                      onRemove: onRemove == null ? null : () => onRemove!(photo),
                    ),
                  ),
                if (photos.length < supportMaxPhotos) _AddTile(onTap: onAdd),
              ],
            ),
          ),
          if (error != null) ...[const SizedBox(height: GtSpace.s2), GtInlineError(message: error)],
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.number, required this.onRemove});

  final SupportPhoto photo;
  final int number;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return SizedBox.square(
      dimension: SupportPhotoRow._tile,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(GtRadius.md),
              child: Image.memory(
                photo.bytes,
                fit: BoxFit.cover,
                cacheWidth: 288,
                semanticLabel: 'Ảnh đính kèm $number',
                errorBuilder: (_, _, _) => ColoredBox(
                  color: c.surfaceSunken,
                  child: Center(child: GtIcon(GtIconName.image, color: c.textSecondary)),
                ),
              ),
            ),
          ),
          // Vùng chạm 48, nút nhìn thấy 28 ở góc ảnh
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: 'Xóa ảnh $number',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: SizedBox.square(
                  dimension: GtSize.controlMd,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      margin: const EdgeInsets.all(GtSpace.s1),
                      padding: const EdgeInsets.all(GtSpace.s1),
                      decoration: BoxDecoration(color: c.surfaceInverse, shape: BoxShape.circle),
                      child: GtIcon(GtIconName.close, size: GtSize.iconSm, color: c.textOnInverse),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return SizedBox.square(
      dimension: SupportPhotoRow._tile,
      child: Material(
        color: c.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GtRadius.md),
          side: BorderSide(color: c.borderStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GtIcon(GtIconName.plus, color: c.textSecondary),
                const SizedBox(height: GtSpace.s1),
                Text('Thêm ảnh', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
