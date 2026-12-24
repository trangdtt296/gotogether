import 'package:flutter/foundation.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_design.g.dart';

/// Bộ giao diện của app (APP-42 BR-14): lưu trên máy, không theo tài khoản nên đăng xuất vẫn giữ.
@Riverpod(keepAlive: true)
class AppDesign extends _$AppDesign {
  @override
  GtDesign build() => GtDesign.values.first;

  /// Gọi một lần từ bootstrap(). Chưa chọn, mã lạ hoặc đọc lỗi thì giữ bộ mặc định.
  Future<void> restore() async {
    try {
      final id = await ref.read(localPrefsStorageProvider).readDesign();
      if (!ref.mounted) return;
      state = GtDesign.values.asNameMap()[id] ?? state;
    } on Object catch (e) {
      debugPrint('AppDesign: đọc bộ giao diện lỗi (${e.runtimeType})');
    }
  }

  /// Đổi ngay trên màn hình; lưu lỗi thì lần mở app sau về bộ đã lưu trước đó.
  Future<void> choose(GtDesign design) async {
    if (design == state) return;
    state = design;
    try {
      await ref.read(localPrefsStorageProvider).saveDesign(design.name);
    } on Object catch (e) {
      debugPrint('AppDesign: lưu bộ giao diện lỗi (${e.runtimeType})');
    }
  }
}
