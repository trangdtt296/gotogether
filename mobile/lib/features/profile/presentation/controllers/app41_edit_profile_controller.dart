import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart'
    show PhotoPickOutcome, showMsgToast;
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app41_edit_profile_controller.freezed.dart';
part 'app41_edit_profile_controller.g.dart';

/// Ô của APP-41 theo thứ tự trên màn hình (để cuộn tới ô lỗi đầu tiên).
enum EditProfileField { name, gender, city }

enum EditLoadStatus { loading, failed, ready }

@freezed
abstract class App41State with _$App41State {
  const factory App41State({
    @Default(EditLoadStatus.loading) EditLoadStatus loadStatus,
    @Default(<City>[]) List<City> cities,

    /// Hồ sơ hiện tại (điền sẵn, E5 để trống nếu chưa tải được).
    Profile? initial,

    /// Tên đã đổi so với hồ sơ hiện tại (so sau khi bỏ khoảng trắng thừa).
    @Default(false) bool nameChanged,
    Gender? gender,
    int? cityId,

    /// Ảnh vừa chọn (đã cắt vuông, nén) và khóa sau khi tải lên.
    Uint8List? photo,
    String? photoKey,
    @Default(false) bool photoUploading,

    /// E4: MSG-41-05 dưới ảnh; ảnh giữ như cũ.
    @Default(false) bool photoUploadFailed,
    @Default(false) bool remoteAvatarRemoved,
    String? nameError,
    String? genderError,
    String? cityError,
    @Default(false) bool isSubmitting,

    /// Đã lưu xong: cho thoát màn hình mà không hỏi bỏ thay đổi (A1).
    @Default(false) bool saved,

    /// E2, E3: banner đầu màn hình (MSG-47-01 / MSG-47-08).
    ErrorBanner? banner,
  }) = _App41State;

  const App41State._();

  bool get hasRemoteAvatar => (initial?.hasAvatar ?? false) && !remoteAvatarRemoved;
  bool get hasAvatar => photo != null || hasRemoteAvatar;

  /// BR-02: có thay đổi so với hồ sơ hiện tại.
  bool get isDirty {
    final p = initial;
    if (p == null) return false;
    return nameChanged ||
        gender != p.gender ||
        cityId != p.mainCityId ||
        photo != null ||
        remoteAvatarRemoved;
  }

  /// Nút "Lưu thay đổi" bấm được: đã tải hồ sơ, có thay đổi, không đang lưu (BR-02, E5).
  bool get canSave => loadStatus == EditLoadStatus.ready && isDirty && !isSubmitting;
}

/// Việc màn hình phải làm sau khi bấm "Lưu thay đổi".
sealed class EditProfileEffect {
  const EditProfileEffect();
}

class EditNoEffect extends EditProfileEffect {
  const EditNoEffect();
}

/// E1: cuộn tới ô lỗi đầu tiên.
class EditFieldError extends EditProfileEffect {
  const EditFieldError(this.field);

  final EditProfileField field;
}

/// Đã lưu: về APP-40 kèm toast MSG-41-01. [photoFailed]: ảnh chưa tải lên được (E4, MSG-41-05).
class EditSaved extends EditProfileEffect {
  const EditSaved({required this.photoFailed});

  final bool photoFailed;
}

/// APP-41 Chỉnh sửa hồ sơ: điền sẵn hồ sơ hiện tại, nhận biết thay đổi (BR-02), ảnh tải lên ngay
/// khi chọn, kiểm tra như APP-05 (trừ ngày sinh, BR-04) và lưu bằng `PATCH /app/me/profile`.
@riverpod
class App41EditProfileController extends _$App41EditProfileController {
  static const photoWaitLimit = Duration(seconds: 5);

  Future<String?>? _upload;
  int _uploadGeneration = 0;
  bool _viewTracked = false;

  @override
  App41State build() {
    unawaited(Future.microtask(load));
    return const App41State();
  }

  ProfileApi get _api => ref.read(profileApiProvider);

  Future<void> load() async {
    state = state.copyWith(loadStatus: EditLoadStatus.loading, banner: null);
    try {
      final profileFuture = guardApi(_api.getProfile);
      final citiesFuture = guardApi(_api.listCities);
      await Future.wait<Object?>([profileFuture, citiesFuture]);
      final profile = await profileFuture;
      final cities = await citiesFuture;
      if (!ref.mounted) return;
      state = state.copyWith(
        loadStatus: EditLoadStatus.ready,
        initial: profile,
        cities: cities,
        gender: profile.gender,
        cityId: profile.mainCityId,
      );
      if (!_viewTracked) {
        _viewTracked = true;
        ref.read(analyticsTrackerProvider).track('profile_edit_view');
      }
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loadStatus: EditLoadStatus.failed, banner: ErrorBanner.fromError(e));
    }
  }

  /// Gõ tên: ẩn lỗi của ô, ghi nhận có đổi hay không (BR-02).
  void onNameChanged(String raw) {
    final initial = state.initial?.displayName ?? '';
    state = state.copyWith(
      nameError: null,
      nameChanged: normalizeDisplayName(raw) != normalizeDisplayName(initial),
    );
  }

  void setGender(Gender gender) => state = state.copyWith(gender: gender, genderError: null);

  void setCity(int cityId) => state = state.copyWith(cityId: cityId, cityError: null);

  /// Chọn / chụp ảnh, tự cắt vuông rồi tải thẳng lên (như APP-05 A1).
  Future<PhotoPickOutcome> pickPhoto(AvatarSource source) async {
    final result = await ref.read(avatarPickerProvider).pick(source);
    if (!ref.mounted) return PhotoPickOutcome.none;
    switch (result) {
      case AvatarPickCancelled():
        return PhotoPickOutcome.none;
      case AvatarPermissionDenied():
        return PhotoPickOutcome.permissionDenied;
      case AvatarInvalid():
        showMsgToast(MsgCode.MSG_05_08); // V-01 (như APP-05): giữ ảnh cũ
        return PhotoPickOutcome.none;
      case AvatarPicked(:final jpegBytes):
        _startUpload(jpegBytes);
        return PhotoPickOutcome.none;
    }
  }

  void removePhoto() {
    _uploadGeneration++;
    _upload = null;
    state = state.copyWith(
      photo: null,
      photoKey: null,
      photoUploading: false,
      photoUploadFailed: false,
      remoteAvatarRemoved: true,
    );
  }

  void _startUpload(Uint8List bytes) {
    final generation = ++_uploadGeneration;
    state = state.copyWith(
      photo: bytes,
      photoKey: null,
      photoUploading: true,
      photoUploadFailed: false,
    );
    _upload = _uploadPhoto(bytes, generation);
  }

  Future<String?> _uploadPhoto(Uint8List bytes, int generation) async {
    try {
      final file = MultipartFile.fromBytes(
        bytes,
        filename: 'avatar.jpg',
        contentType: DioMediaType('image', 'jpeg'),
      );
      final res = await guardApi(() => _api.uploadAvatar(file));
      if (!ref.mounted || generation != _uploadGeneration) return null;
      state = state.copyWith(photoKey: res.avatarKey, photoUploading: false);
      return res.avatarKey;
    } on AppFailure catch (f) {
      if (!ref.mounted || generation != _uploadGeneration) return null;
      // E4: giữ ảnh cũ, báo MSG-41-05 dưới ảnh; các thông tin chữ vẫn lưu được
      state = state.copyWith(photo: null, photoKey: null, photoUploading: false);
      if (f.msgCode == MsgCode.MSG_05_08 || f.statusCode == 413) {
        showMsgToast(MsgCode.MSG_05_08);
      } else {
        state = state.copyWith(photoUploadFailed: true);
      }
      return null;
    }
  }

  /// AC-01: bấm "Lưu thay đổi".
  Future<EditProfileEffect> submit(String rawName) async {
    if (!state.canSave) return const EditNoEffect();

    // V-01 (như APP-05): hiện lỗi mọi ô có vấn đề cùng lúc, không gửi lên máy chủ
    final nameCode = displayNameError(rawName);
    final next = state.copyWith(
      nameError: nameCode == null ? null : msgBody(nameCode),
      genderError: state.gender == null ? msgBody(MsgCode.MSG_05_12) : null,
      cityError: state.cityId == null ? msgBody(MsgCode.MSG_05_07) : null,
    );
    final errorFields = [
      if (next.nameError != null) EditProfileField.name,
      if (next.genderError != null) EditProfileField.gender,
      if (next.cityError != null) EditProfileField.city,
    ];
    if (errorFields.isNotEmpty) {
      state = next;
      return EditFieldError(errorFields.first);
    }

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final photoKey = await _awaitPhoto();
      // E4: ảnh chưa lên được thì chỉ lưu phần chữ, ảnh giữ như cũ
      final photoFailed = state.photo != null && photoKey == null;
      final request = UpdateProfileRequest(
        displayName: normalizeDisplayName(rawName),
        gender: state.gender!,
        mainCityId: state.cityId!,
        avatarAction: photoKey != null
            ? AvatarAction.set
            : (state.remoteAvatarRemoved ? AvatarAction.remove : AvatarAction.keep),
        avatarKey: photoKey,
      );
      final changed = [
        if (state.nameChanged) 'name',
        if (state.gender != state.initial?.gender) 'gender',
        if (state.cityId != state.initial?.mainCityId) 'city',
        if (photoKey != null || state.remoteAvatarRemoved) 'photo',
      ];
      await guardApi(() => _api.updateProfile(request));
      // Mục 12: profile_edit ghi các trường đã đổi
      ref.read(analyticsTrackerProvider).track('profile_edit', {'fields': changed.join(',')});
      state = state.copyWith(saved: true);
      return EditSaved(photoFailed: photoFailed);
    } on AppFailure catch (f) {
      return _handleFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  Future<String?> _awaitPhoto() async {
    if (state.photo == null) return null;
    if (state.photoKey != null) return state.photoKey;
    final upload = _upload;
    if (upload == null) return null;
    return await upload.timeout(photoWaitLimit, onTimeout: () => null);
  }

  EditProfileEffect _handleFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E2: banner MSG-41-03 (dùng MSG-47-01), giữ nội dung đang sửa
      state = state.copyWith(banner: ErrorBanner.network);
      return const EditNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_05_01:
      case MsgCode.MSG_05_02:
      case MsgCode.MSG_05_03:
      case MsgCode.MSG_05_04:
        state = state.copyWith(nameError: f.message);
        return const EditFieldError(EditProfileField.name);
      case MsgCode.MSG_05_12:
        state = state.copyWith(genderError: f.message);
        return const EditFieldError(EditProfileField.gender);
      case MsgCode.MSG_05_07:
        state = state.copyWith(cityError: f.message);
        return const EditFieldError(EditProfileField.city);
    }
    // E3: máy chủ lỗi → banner MSG-47-08
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    return const EditNoEffect();
  }
}
