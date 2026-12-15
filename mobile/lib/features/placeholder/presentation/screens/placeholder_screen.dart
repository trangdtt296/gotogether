/// Khung tạm cho màn hình chưa làm: có nút quay lại để đi thử luồng. Thay bằng màn thật khi làm
/// ticket tương ứng (xem `code`).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    super.key,
    required this.code,
    required this.title,
    this.ticket,
    this.showBack = true,
    this.details = const [],
  });

  /// Mã SRS, vd `APP-18`.
  final String code;
  final String title;

  /// Ticket Jira sẽ làm màn này, vd `KAN-54`.
  final String? ticket;
  final bool showBack;

  /// Dòng thông tin tham số route (để kiểm tra điều hướng truyền đúng dữ liệu).
  final List<String> details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            if (showBack)
              Padding(
                padding: const EdgeInsets.all(GtSpace.s3),
                child: Semantics(
                  button: true,
                  label: 'Quay lại',
                  excludeSemantics: true,
                  child: Material(
                    color: c.surfaceCard,
                    shape: CircleBorder(side: BorderSide(color: c.borderHairline, width: 1.5)),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.canPop() ? context.pop() : context.go(Routes.app07Home),
                      child: SizedBox.square(
                        dimension: GtSize.touchMin,
                        child: Center(child: GtIcon(GtIconName.arrowLeft, color: c.textPrimary)),
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(GtSpace.s6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GtBadge(label: code, icon: GtIconName.clock),
                    const SizedBox(height: GtSpace.s3),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GtTextStyles.displayMd.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: GtSpace.s2),
                    Text(
                      ticket == null
                          ? 'Màn hình này đang được phát triển.'
                          : 'Màn hình này đang được phát triển ($ticket).',
                      textAlign: TextAlign.center,
                      style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                    ),
                    for (final d in details)
                      Text(d, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
