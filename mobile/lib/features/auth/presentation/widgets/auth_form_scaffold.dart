import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Khung chung của các màn hình form auth (APP-03, 04, 49, 52): nền trang, bấm ra ngoài ô nhập thì
/// ẩn bàn phím (kéo nội dung không ẩn, để vừa gõ vừa cuộn xem được), nội dung cuộn được.
///
/// Quy ước khi đang gửi (BR-11): mọi nút, link, nút quay lại trên màn hình truyền `null` (mờ đi, không
/// bấm được) và nút quay lại của hệ thống không làm gì. Banner lỗi mạng / máy chủ dùng banner chung APP-47
/// (`ref.listenErrorBanner`).
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    super.key,
    required this.children,
    this.padding = defaultPadding,
    this.autofill = false,
    this.bottom,
  });

  static const defaultPadding = EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s5);

  /// Nội dung form, xếp dọc, rộng hết hàng.
  final List<Widget> children;

  final EdgeInsets padding;

  /// Bọc nội dung trong [AutofillGroup] (ô tên đăng nhập + mật khẩu).
  final bool autofill;

  /// Nút cố định dưới đáy màn hình ([GtBottomBar]); null thì không có.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return Scaffold(
      bottomNavigationBar: bottom == null ? null : GtBottomBar(child: bottom!),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: padding,
            child: autofill ? AutofillGroup(child: form) : form,
          ),
        ),
      ),
    );
  }
}
