import 'dart:typed_data';

import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ảnh đại diện tròn (APP-05 BR-05, dùng lại ở hồ sơ, nhóm): ưu tiên ảnh trên máy [bytes], rồi ảnh
/// mạng [url]; không có ảnh thì chữ cái đầu của [name] trên nền brand-coral; tên trống thì hình người
/// mặc định. Ảnh mạng lỗi thì về chữ cái đầu.
class GtAvatar extends StatelessWidget {
  const GtAvatar({super.key, this.size = GtSize.avatar, this.bytes, this.url, this.name});

  final double size;
  final Uint8List? bytes;
  final String? url;
  final String? name;

  /// Tối đa 2 chữ cái đầu: chữ đầu của từ đầu và từ cuối, viết hoa ("Minh Anh" → "MA").
  static String initialsOf(String? name) {
    final words = (name ?? '').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    String first(String w) => w.characters.first.toUpperCase();
    return words.length == 1 ? first(words.first) : first(words.first) + first(words.last);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final fallback = _Fallback(size: size, initials: initialsOf(name));
    Widget child;
    if (bytes != null) {
      child = Image.memory(bytes!, fit: BoxFit.cover, width: size, height: size);
    } else if (url != null && url!.isNotEmpty) {
      child = Image.network(
        url!,
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      child = fallback;
    }
    return ClipOval(
      child: ColoredBox(
        color: c.surfaceCard,
        child: SizedBox.square(dimension: size, child: child),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.size, required this.initials});

  final double size;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    if (initials.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surfaceCard,
          border: Border.all(color: c.borderDefault, width: 2),
        ),
        child: Center(
          child: GtIcon(GtIconName.profile, size: size * 0.43, color: c.textMuted),
        ),
      );
    }
    return ColoredBox(
      color: c.brandCoral,
      child: Center(
        child: Text(
          initials,
          style: GtTextStyles.displayLg.copyWith(color: c.textOnBrand, fontSize: size * 0.34),
        ),
      ),
    );
  }
}
