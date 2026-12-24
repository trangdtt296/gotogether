import 'dart:typed_data';

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/poster_models.dart';
import 'package:material_ui/material_ui.dart';

/// Kích thước thiết kế của poster. Xuất ảnh nhân 3: 1080 × 1920 (9:16) và 1080 × 1080 (1:1)
/// (APP-25 NFR).
const double posterDesignWidth = 360;

double posterDesignHeight(PosterAspect aspect) =>
    aspect == PosterAspect.portrait ? 640 : posterDesignWidth;

/// Poster cuối mùa (APP-25 BR-04): tên hiển thị, mùa, thành phố, ảnh kép, số tem, số
/// tem hiếm, nhóm và hạng, logo. Không có tên thật hay thông tin liên hệ của người khác.
class PosterCanvas extends StatelessWidget {
  const PosterCanvas({
    super.key,
    required this.data,
    required this.aspect,
    required this.photos,
    this.background,
  });

  final PosterData data;
  final PosterAspect aspect;

  /// Ảnh theo thứ tự các ô; null là ô chưa có ảnh (đang tải, hoặc thiếu ảnh: thay bằng con tem, E1).
  final List<Uint8List?> photos;

  /// Ảnh nền của mẫu (ADM-20); null là mẫu "Cơ bản", nền và chữ theo bộ giao diện đang chọn
  /// (APP-42 BR-14).
  final ImageProvider? background;

  /// BR-02: "Mùa x, đang diễn ra" hoặc "Tổng kết mùa x".
  String get seasonLabel {
    final name = data.seasonName ?? '';
    if (data.finalized) return 'Tổng kết ${_lowerFirst(name)}';
    return '$name, đang diễn ra';
  }

  static String _lowerFirst(String s) => s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final image = background;
    if (image == null) return Builder(builder: _poster);
    // Chữ trên ảnh nền không theo bộ giao diện của máy: nền sáng dùng màu bộ sáng, nền tối bộ tối
    final design = data.template?.textTone == PosterTextTone.light
        ? GtDesign.night
        : GtDesign.sunset;
    return Theme(
      data: Theme.of(context)
          .copyWith(brightness: design.brightness, extensions: [design.colors, design.shadows]),
      child: Builder(builder: _poster),
    );
  }

  Widget _poster(BuildContext context) {
    final c = context.gt;
    final square = aspect == PosterAspect.square;
    final pad = square ? GtSpace.s4 : GtSpace.s6;
    return SizedBox(
      width: posterDesignWidth,
      height: posterDesignHeight(aspect),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfacePage,
          image: background == null
              ? null
              : DecorationImage(image: background!, fit: BoxFit.cover, onError: (_, _) {}),
        ),
        child: Padding(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GtLogo(size: square ? 24 : 32),
                  const SizedBox(width: GtSpace.s2),
                  // Chiếm hết phần còn lại để "Mùa x, đang diễn ra" không bị cắt (BR-02)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: GtSpace.s3,
                          vertical: GtSpace.s1,
                        ),
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(GtRadius.pill),
                        ),
                        child: Text(
                          seasonLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GtTextStyles.caption.copyWith(color: c.textOnAccent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: square ? GtSpace.s2 : GtSpace.s4),
              Text(
                data.cityName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (square ? GtTextStyles.displaySm : GtTextStyles.displayMd).copyWith(
                  color: c.textPrimary,
                ),
              ),
              SizedBox(height: square ? GtSpace.s2 : GtSpace.s4),
              Expanded(
                child: _Photos(aspect: aspect, photos: photos),
              ),
              SizedBox(height: square ? GtSpace.s2 : GtSpace.s4),
              _Stats(data: data, compact: square),
              SizedBox(height: square ? GtSpace.s1 : GtSpace.s2),
              Text(
                'của ${data.displayName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.aspect, required this.photos});

  final PosterAspect aspect;
  final List<Uint8List?> photos;

  @override
  Widget build(BuildContext context) {
    final count = aspect.photoCount;
    Widget cell(int i) => _PhotoCell(bytes: i < photos.length ? photos[i] : null);
    if (aspect == PosterAspect.square) {
      return Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: GtSpace.s2),
            Expanded(child: cell(i)),
          ],
        ],
      );
    }
    // 9:16: lưới 2 × 2
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: GtSpace.s2),
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col > 0) const SizedBox(width: GtSpace.s2),
                  Expanded(child: cell(row * 2 + col)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PhotoCell extends StatelessWidget {
  const _PhotoCell({required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return ClipRRect(
      borderRadius: BorderRadius.circular(GtRadius.md),
      child: bytes == null
          // E1: thiếu ảnh thì thay bằng con tem
          ? ColoredBox(
              color: c.surfaceSunken,
              child: Center(child: GtIcon(GtIconName.star, size: 36, color: c.accent)),
            )
          : Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.data, required this.compact});

  final PosterData data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final group = data.group;
    Widget stat(String value, String label) => Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: GtTextStyles.displaySm.copyWith(color: c.actionText)),
        const SizedBox(width: GtSpace.s1),
        Text(label, style: GtTextStyles.bodySm.copyWith(color: c.textPrimary)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: GtSpace.s4,
          children: [
            stat('${data.stampCount}', 'tem'),
            // Tem hiếm phát triển sau (QĐ-65): chỉ hiện khi có
            if (data.rareStampCount > 0) stat('${data.rareStampCount}', 'tem hiếm'),
          ],
        ),
        if (group != null) ...[
          SizedBox(height: compact ? 0 : GtSpace.s1),
          Text(
            'Nhóm ${group.name} · Hạng ${group.rank}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
          ),
        ],
      ],
    );
  }
}
