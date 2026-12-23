import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/support/data/device_details.dart';
import 'package:gotogether/features/support/data/support_api.dart';
import 'package:gotogether/features/support/data/support_photo_picker.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'app43_support_controller.freezed.dart';
part 'app43_support_controller.g.dart';

@freezed
abstract class App43State with _$App43State {
  const factory App43State({
    SupportCategory? category,
    @Default(<SupportPhoto>[]) List<SupportPhoto> photos,
    String? categoryError,
    String? descriptionError,
    String? photoError,
    @Default(false) bool isSubmitting,

    /// Đã gửi xong: cho thoát mà không hỏi.
    @Default(false) bool sent,
    ErrorBanner? banner,
  }) = _App43State;
}

/// Kết quả bấm nút gửi để màn hình xử lý tiếp.
sealed class SupportSubmitResult {
  const SupportSubmitResult();
}

class SupportSent extends SupportSubmitResult {
  const SupportSent();
}

/// Đã báo lỗi dưới ô hoặc bằng banner.
class SupportNotSent extends SupportSubmitResult {
  const SupportNotSent();
}

/// V-05: MSG-43-09 với số báo cáo tối đa đang áp dụng.
class SupportLimitReached extends SupportSubmitResult {
  const SupportLimitReached(this.message);

  final String message;
}

int _length(String description) => description.trim().runes.length;

/// Nút gửi chỉ mở khi mô tả đủ dài và không quá dài (AC-02).
bool isSupportDescriptionValid(String description) {
  final length = _length(description);
  return length >= supportDescriptionMin && length <= supportDescriptionMax;
}

/// APP-43 Báo cáo sự cố và Hỗ trợ; [initial] là danh mục chọn sẵn (APP-41 BR-04).
@riverpod
class App43Support extends _$App43Support {
  @override
  App43State build(SupportCategory? initial) => App43State(category: initial);

  /// Mã của lần gửi chưa rõ kết quả: "Thử lại" cùng nội dung thì máy chủ không tạo báo cáo thứ hai.
  /// Đổi nội dung thì dùng mã mới.
  String? _requestId;
  String? _requestDescription;

  // AC-01
  void selectCategory(SupportCategory category) {
    if (category == state.category) return;
    _requestId = null;
    state = state.copyWith(category: category, categoryError: null);
  }

  // AC-02: quá dài thì báo ngay; quá ngắn chỉ báo khi rời ô, để không báo lúc đang gõ
  void onDescriptionChanged(String text) {
    final length = _length(text);
    if (length > supportDescriptionMax) {
      state = state.copyWith(descriptionError: msgBody(MsgCode.MSG_43_08));
    } else if (length >= supportDescriptionMin || length == 0 || _isTooLongError) {
      state = state.copyWith(descriptionError: null);
    }
  }

  bool get _isTooLongError => state.descriptionError == msgBody(MsgCode.MSG_43_08);

  /// Rời ô mô tả: báo điều còn thiếu khiến nút gửi bị khóa (V-01, V-02).
  void onDescriptionLeft(String text) {
    final length = _length(text);
    if (length == 0) return;
    if (length < supportDescriptionMin) {
      state = state.copyWith(descriptionError: msgBody(MsgCode.MSG_43_07));
    } else if (state.category == null) {
      state = state.copyWith(categoryError: msgBody(MsgCode.MSG_43_06));
    }
  }

  // AC-03, A1, E3
  Future<void> addPhotos() async {
    final room = supportMaxPhotos - state.photos.length;
    if (room <= 0) return;
    final pick = await ref.read(supportPhotoPickerProvider).pick(room);
    if (!ref.mounted || (pick.photos.isEmpty && !pick.hasInvalid)) return;
    if (pick.photos.isNotEmpty) _requestId = null;
    state = state.copyWith(
      photos: [...state.photos, ...pick.photos],
      photoError: pick.hasInvalid ? msgBody(MsgCode.MSG_43_05) : null,
    );
  }

  void removePhoto(SupportPhoto photo) {
    _requestId = null;
    state = state.copyWith(
      photos: [
        for (final p in state.photos)
          if (!identical(p, photo)) p,
      ],
      photoError: null,
    );
  }

  // AC-04
  Future<SupportSubmitResult> submit(String rawDescription) async {
    final category = state.category;
    final description = rawDescription.trim();
    if (state.isSubmitting || category == null || !isSupportDescriptionValid(description)) {
      return const SupportNotSent();
    }
    if (_requestDescription != description) _requestId = null;
    _requestDescription = description;
    final requestId = _requestId ??= const Uuid().v4();
    final photos = state.photos;
    state = state.copyWith(isSubmitting: true, banner: null, photoError: null);
    try {
      final device = await ref.read(deviceDetailsProvider.future);
      await ref
          .read(supportApiProvider)
          .submit(
            supportSubmitOptions,
            requestId: requestId,
            category: category.apiValue,
            description: description,
            appVersion: ref.read(appVersionProvider),
            osVersion: device.os,
            deviceModel: device.model,
            photos: [
              for (final (i, p) in photos.indexed)
                MultipartFile.fromBytes(
                  p.bytes,
                  filename: 'photo-$i.${p.isPng ? 'png' : 'jpg'}',
                  contentType: DioMediaType('image', p.isPng ? 'png' : 'jpeg'),
                ),
            ],
          );
      // Mục 13: support_report_submit
      ref.read(analyticsTrackerProvider).track('support_report_submit', {
        'category': category.apiValue,
        'photo_count': photos.length,
      });
      if (ref.mounted) state = state.copyWith(sent: true);
      return const SupportSent();
    } on DioException catch (e) {
      return ref.mounted ? _handleFailure(e) : const SupportNotSent();
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  SupportSubmitResult _handleFailure(DioException e) {
    // E2: quá giờ chờ phản hồi là lỗi máy chủ (MSG-47-08), không phải mất mạng như mặc định của app
    if (e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.sendTimeout) {
      state = state.copyWith(banner: ErrorBanner.server);
      return const SupportNotSent();
    }
    final f = AppFailure.fromDio(e);
    switch (f.msgCode) {
      case MsgCode.MSG_43_05:
        state = state.copyWith(photoError: f.message);
      case MsgCode.MSG_43_06:
        state = state.copyWith(categoryError: f.message);
      case MsgCode.MSG_43_07:
      case MsgCode.MSG_43_08:
        state = state.copyWith(descriptionError: f.message);
      case MsgCode.MSG_43_09:
        return SupportLimitReached(f.message ?? '');
      default:
        // E1: mất mạng; E2: lỗi khác
        state = state.copyWith(
          banner: f.kind == FailureKind.network ? ErrorBanner.network : ErrorBanner.forUnhandled(f),
        );
    }
    return const SupportNotSent();
  }
}
