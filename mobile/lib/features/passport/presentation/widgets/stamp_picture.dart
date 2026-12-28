import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:material_ui/material_ui.dart';

/// Hình ở giữa con tem, tô một màu mực (ADM-20 BR-06): hình admin tải lên, hình có sẵn theo khóa.
/// Không có hình, khóa lạ hay tải lỗi thì dùng hình theo độ khó.
class StampPicture extends StatelessWidget {
  const StampPicture({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
    this.difficulty = PassportDifficulty.easy,
    this.fallback,
  });

  final StampIcon? icon;
  final PassportDifficulty difficulty;
  final double size;
  final Color color;

  /// Thay cho hình theo độ khó, dùng ở huy hiệu (APP-26).
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final motif = fallback ?? StampMotif(difficulty: difficulty, size: size, color: color);
    if (icon?.imageUrl case final url?) {
      return Image(
        image: _uploaded(url),
        width: size,
        height: size,
        color: color,
        colorBlendMode: BlendMode.srcIn,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => motif,
      );
    }
    final asset = GtStampAssets.byKey[icon?.key];
    if (asset == null) return motif;
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}

// Đủ nét cho con tem lớn nhất trên ảnh chia sẻ
ImageProvider _uploaded(String url) => ResizeImage(NetworkImage(url), width: 256);

/// Chờ hình tải lên hiện xong trước khi chụp ảnh chia sẻ; mạng chậm hay lỗi thì vẫn chụp tiếp.
Future<void> precacheStampPicture(BuildContext context, StampIcon? icon) async {
  final url = icon?.imageUrl;
  if (url == null) return;
  await precacheImage(
    _uploaded(url),
    context,
    onError: (_, _) {},
  ).timeout(const Duration(seconds: 3), onTimeout: () {});
  await WidgetsBinding.instance.endOfFrame;
}
