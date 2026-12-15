import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_back_button.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// AppBar (design system · AppBar): cao 56 + safe area, nền surface-page, tiêu đề display-sm canh
/// trái một dòng. Không bóng; khi nội dung cuộn hiện 1px border-hairline ở đáy.
/// Tiêu đề phải khớp tên màn hình trong SRS (vd "Hộ chiếu của tôi" = APP-22).
class GtAppBar extends StatefulWidget implements PreferredSizeWidget {
  const GtAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.showBack,
    this.onBack,
    this.bottom,
  });

  final String title;
  final List<Widget> actions;

  /// null = tự hiện nút quay lại khi có trang trước.
  final bool? showBack;
  final VoidCallback? onBack;

  /// Vd TabBar ngay dưới AppBar (theme đã chỉnh gạch dưới 3px action).
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(GtSize.appbar + (bottom?.preferredSize.height ?? 0));

  @override
  State<GtAppBar> createState() => _GtAppBarState();
}

class _GtAppBarState extends State<GtAppBar> {
  ScrollNotificationObserverState? _observer;
  bool _scrolled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context)?..addListener(_onScroll);
  }

  void _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return;
    final scrolled = n.metrics.extentBefore > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final w = widget;
    final canPop = w.showBack ?? ModalRoute.of(context)?.canPop ?? false;
    return AppBar(
      automaticallyImplyLeading: false,
      leading: canPop
          ? Padding(
              padding: const EdgeInsets.only(left: GtSpace.s4),
              child: Center(
                child: GtBackButton(onPressed: w.onBack ?? () => Navigator.of(context).maybePop()),
              ),
            )
          : null,
      leadingWidth: GtSpace.s4 + GtSize.touchMin,
      titleSpacing: canPop ? GtSpace.s3 : GtSpace.s4,
      title: Text(w.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        ...w.actions,
        const SizedBox(width: GtSpace.s1),
      ],
      bottom: w.bottom,
      // Tín hiệu cuộn duy nhất: đường kẻ hairline ở đáy
      shape: Border(bottom: BorderSide(color: _scrolled ? c.borderHairline : Colors.transparent)),
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    );
  }
}

/// Nút chỉ có icon: vùng chạm 48×48, bắt buộc có [tooltip] (cũng là nhãn trình đọc màn hình).
class GtIconButton extends StatelessWidget {
  const GtIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
    this.color,
    this.flipX = false,
  });

  final GtIconName icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badgeCount;
  final Color? color;

  /// Lật ngang (vd dùng chevron-right làm nút quay lại).
  final bool flipX;

  @override
  Widget build(BuildContext context) {
    Widget glyph = GtIcon(icon, color: color ?? context.gt.textPrimary);
    if (flipX) glyph = Transform.flip(flipX: true, child: glyph);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: GtSize.controlMd, height: GtSize.controlMd),
      icon: badgeCount > 0
          ? Badge(
              backgroundColor: Colors.transparent,
              padding: EdgeInsets.zero,
              offset: const Offset(8, -6),
              label: GtCountBadge(count: badgeCount),
              child: glyph,
            )
          : glyph,
    );
  }
}
