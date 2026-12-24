import 'dart:async';
import 'dart:typed_data';

import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/passport/data/poster_api.dart';
import 'package:gotogether/features/passport/domain/poster_models.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app25_poster_controller.g.dart';

/// APP-25: poster của riêng người dùng ở một thành phố. Mỗi lần mở lấy lại từ máy chủ (QĐ-15);
/// khổ và ảnh đã chọn do máy chủ lưu theo User ID (BR-06).
@riverpod
class App25Poster extends _$App25Poster {
  @override
  Future<PosterData> build(int cityId, int? seasonId) async {
    final data = await guardApi(
      () => ref.watch(posterApiProvider).getPoster(cityId, seasonId: seasonId),
    );
    ref.read(analyticsTrackerProvider).track('poster_view', {
      'locked': !data.unlocked,
      // Premium phát triển sau (QĐ-65): MVP chưa có tài khoản Premium
      'premium': false,
    });
    return data;
  }

  /// A1, AC-01: đổi khổ; bản xem trước dựng lại ngay, lưu lên máy chủ ở nền.
  Future<void> setAspect(PosterAspect aspect) {
    final data = state.value;
    if (data == null || data.aspect == aspect) return Future.value();
    return _save(data.copyWith(aspect: aspect));
  }

  /// AC-05: "Xong" áp dụng ảnh và thứ tự đã chọn; [ids] null là "Tự chọn lại" (BR-03).
  Future<void> setSelection(List<int>? ids) {
    final data = state.value;
    if (data == null) return Future.value();
    return _save(data.copyWith(selectedStampIds: ids));
  }

  /// A3, AC-02: đổi mẫu poster.
  Future<void> setTemplate(int id) {
    final data = state.value;
    if (data == null || data.template?.id == id) return Future.value();
    return _save(data.copyWith(templateId: id));
  }

  Future<void> _save(PosterData next) async {
    final seasonId = next.seasonId;
    // Cập nhật ngay trên máy, lưu sau: bản xem trước phải dựng lại trong 1 giây
    final before = state;
    state = AsyncData(next);
    if (seasonId == null) return;
    try {
      await guardApi(
        () => ref
            .read(posterApiProvider)
            .saveSetting(
              PosterSettingBody(
                cityId: next.cityId,
                seasonId: seasonId,
                aspect: next.aspect,
                selectedStampIds: next.selectedStampIds,
                templateId: next.templateId,
              ),
            ),
      );
    } on Object catch (e) {
      // Lưu lỗi: về lựa chọn cũ, báo bằng banner chung và cho thử lại (APP-47 BR-02)
      state = before;
      ref
          .read(systemOverlayControllerProvider.notifier)
          .showBanner(ErrorBanner.fromError(e), onRetry: () => _save(next));
    }
  }
}

/// Ảnh nền của mẫu poster (ADM-20): ảnh công khai, không gửi kèm phiên đăng nhập. Test override được.
@Riverpod(keepAlive: true)
ImageProvider Function(String url) posterBackground(Ref ref) => NetworkImage.new;

/// Ảnh kép của một tem để dựng poster. Giữ trong bộ nhớ ít phút để đổi khổ, mở bảng chọn ảnh không
/// phải tải lại. [thumb] true: ảnh thu nhỏ cho lưới chọn ảnh.
@riverpod
Future<Uint8List> app25Photo(Ref ref, int stampId, {bool thumb = false}) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), link.close);
  ref.onDispose(timer.cancel);
  final bytes = await guardApi(() => ref.watch(posterApiProvider).getPhoto(stampId, thumb: thumb));
  return Uint8List.fromList(bytes);
}
