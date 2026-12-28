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
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/controllers/session_check_controller.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app05_profile_setup_controller.freezed.dart';
part 'app05_profile_setup_controller.g.dart';

/// Ô của APP-05 theo thứ tự trên màn hình (để cuộn tới ô lỗi đầu tiên, E1).
enum ProfileField { name, birthDate, gender, city }

/// Tải dữ liệu ban đầu (hồ sơ điền sẵn, danh sách thành phố).
enum ProfileLoadStatus { loading, failed, ready }

@freezed
abstract class App05State with _$App05State {
  const factory App05State({
    @Default(ProfileLoadStatus.loading) ProfileLoadStatus loadStatus,

    /// Thành phố đang hoạt động (BR-04, ADM-18).
    @Default(<City>[]) List<City> cities,

    /// Tên điền sẵn từ Google (A2), đã cắt còn 30 ký tự. Màn hình điền vào ô một lần.
    String? prefillName,

    /// Ảnh hiện có trên máy chủ (ảnh Google điền sẵn, BR-06).
    String? remoteAvatarUrl,

    /// Có ảnh hiện có trên máy chủ (kể cả khi chưa có địa chỉ xem được).
    @Default(false) bool hasRemoteAvatar,

    /// Người dùng đã xóa ảnh hiện có (AC-03).
    @Default(false) bool remoteAvatarRemoved,

    /// Ảnh vừa chọn, đã cắt vuông ở giữa (A1 bước 3).
    Uint8List? photo,

    /// Khóa ảnh vừa chọn sau khi tải lên xong.
    String? photoKey,

    /// Ảnh vừa chọn đang tải lên.
    @Default(false) bool photoUploading,

    /// Ảnh vừa chọn tải lên lỗi (E5): hồ sơ vẫn lưu, không kèm ảnh.
    @Default(false) bool photoUploadFailed,
    DateTime? birthDate,
    Gender? gender,
    int? cityId,
    String? nameError,
    String? birthDateError,
    String? genderError,
    String? cityError,

    /// Đang lưu (STT 12: vòng xoay, khóa bấm lặp).
    @Default(false) bool isSubmitting,

    /// Banner đầu màn hình: mất mạng (MSG-05-10 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
    ErrorBanner? banner,
    @Default(SignupMethod.emailPassword) SignupMethod signupMethod,
  }) = _App05State;

  const App05State._();

  /// Đang có ảnh đại diện để hiện (ảnh vừa chọn hoặc ảnh hiện có chưa bị xóa).
  bool get hasAvatar => photo != null || (hasRemoteAvatar && !remoteAvatarRemoved);
}

/// Việc màn hình phải làm sau khi bấm "Tiếp tục".
sealed class ProfileSubmitEffect {
  const ProfileSubmitEffect();
}

class ProfileNoEffect extends ProfileSubmitEffect {
  const ProfileNoEffect();
}

/// E1: cuộn tới ô lỗi đầu tiên.
class ProfileFieldError extends ProfileSubmitEffect {
  const ProfileFieldError(this.field);

  final ProfileField field;
}

/// E7: popup MSG-05-13 (chưa đủ 16 tuổi), chưa gửi hồ sơ.
class ProfileUnderage extends ProfileSubmitEffect {
  const ProfileUnderage();
}

/// Đã lưu hồ sơ: sang APP-06. [photoFailed]: ảnh chưa tải lên được (E5, toast MSG-05-11).
class ProfileSaved extends ProfileSubmitEffect {
  const ProfileSaved({required this.photoFailed});

  final bool photoFailed;
}

/// Hồ sơ đã được tạo trước đó (máy chủ báo 409): đi tiếp như đã lưu.
class ProfileAlreadyCompleted extends ProfileSubmitEffect {
  const ProfileAlreadyCompleted();
}

/// Kết quả chọn ảnh cho màn hình.
enum PhotoPickOutcome { none, permissionDenied }

/// Điều phối APP-05 Tạo hồ sơ: tải dữ liệu điền sẵn, ảnh đại diện (A1), kiểm tra trên máy (V-01 tới
/// V-10), lưu hồ sơ và đổi mã lỗi máy chủ thành lỗi dưới từng ô.
///
/// Chưa đủ 16 tuổi: MVP chỉ chặn ở app và máy chủ, không khóa tài khoản / xóa dữ liệu (E7 bước 3,
/// BR-11 – quyết định ngày 05/12/2026, docs/ba-notes.md).
@riverpod
class App05ProfileSetupController extends _$App05ProfileSetupController {
  /// NFR mục 11: tải ảnh không chặn người dùng quá 5 giây khi lưu hồ sơ.
  static const photoWaitLimit = Duration(seconds: 5);

  Future<String?>? _upload;
  int _uploadGeneration = 0;
  bool _viewTracked = false;

  @override
  App05State build() {
    unawaited(Future.microtask(load));
    return const App05State();
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);
  ProfileApi get _api => ref.read(profileApiProvider);

  /// Tải hồ sơ (tên, ảnh điền sẵn – BR-06) và danh sách thành phố (BR-04).
  Future<void> load() async {
    state = state.copyWith(loadStatus: ProfileLoadStatus.loading, banner: null);
    try {
      final profileFuture = guardApi(_api.getProfile);
      final citiesFuture = guardApi(_api.listCities);
      // Chờ cả hai (lỗi của lời gọi còn lại không bị bỏ sót), rồi lấy kết quả
      await Future.wait<Object?>([profileFuture, citiesFuture]);
      final profile = await profileFuture;
      final cities = await citiesFuture;
      if (!ref.mounted) return;
      final name = profile.displayName;
      state = state.copyWith(
        loadStatus: ProfileLoadStatus.ready,
        cities: cities,
        // A2: tên Google dài hơn 30 ký tự thì cắt còn 30
        prefillName: name == null
            ? null
            : String.fromCharCodes(name.runes.take(displayNameMaxLength)),
        remoteAvatarUrl: profile.avatarUrl,
        hasRemoteAvatar: profile.hasAvatar,
        signupMethod: profile.signupMethod,
      );
      if (!_viewTracked) {
        _viewTracked = true;
        _analytics.track('profile_view', {'signupMethod': profile.signupMethod.analyticsValue});
        if (profile.hasAvatar) _analytics.track('profile_photo', {'source': 'google'});
      }
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadStatus: ProfileLoadStatus.failed,
        banner: ErrorBanner.fromError(e),
      );
    }
  }

  /// AC-04: gõ tên thì ẩn lỗi của ô tên.
  void onNameChanged() {
    if (state.nameError != null) state = state.copyWith(nameError: null);
  }

  /// AC-06 "Xong": điền ngày đã chọn, ẩn lỗi của ô.
  void setBirthDate(DateTime date) =>
      state = state.copyWith(birthDate: dateOnly(date), birthDateError: null);

  /// AC-07: chọn giới tính.
  void setGender(Gender gender) => state = state.copyWith(gender: gender, genderError: null);

  /// AC-07: chọn thành phố chính.
  void setCity(int cityId) => state = state.copyWith(cityId: cityId, cityError: null);

  /// AC-02: chụp / chọn ảnh, tự cắt vuông ở giữa rồi tải thẳng lên (A1).
  Future<PhotoPickOutcome> pickPhoto(AvatarSource source) async {
    final result = await ref.read(avatarPickerProvider).pick(source);
    if (!ref.mounted) return PhotoPickOutcome.none;
    switch (result) {
      case AvatarPickCancelled():
        return PhotoPickOutcome.none;
      case AvatarPermissionDenied():
        return PhotoPickOutcome.permissionDenied; // E4
      case AvatarInvalid():
        _photoInvalid(); // E3: giữ ảnh cũ
        return PhotoPickOutcome.none;
      case AvatarPicked(:final jpegBytes):
        _analytics.track('profile_photo', {'source': source.analyticsValue});
        _startUpload(jpegBytes);
        return PhotoPickOutcome.none;
    }
  }

  /// AC-03: xóa ảnh, về ảnh mặc định (A1 bước 4).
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
    final previous = state;
    final generation = ++_uploadGeneration;
    state = state.copyWith(
      photo: bytes,
      photoKey: null,
      photoUploading: true,
      photoUploadFailed: false,
    );
    _upload = _uploadPhoto(bytes, generation, previous);
  }

  /// A1 bước 3: tải lên ngay sau khi chọn. Trả khóa ảnh, hoặc `null` nếu lỗi / đã bị thay.
  Future<String?> _uploadPhoto(Uint8List bytes, int generation, App05State previous) async {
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
      if (f.msgCode == MsgCode.MSG_05_08 || f.statusCode == 413) {
        // E3: máy chủ báo sai định dạng / quá dung lượng → MSG-05-08, giữ ảnh cũ
        _uploadGeneration++;
        state = state.copyWith(
          photo: previous.photo,
          photoKey: previous.photoKey,
          photoUploading: false,
          photoUploadFailed: previous.photoUploadFailed,
        );
        _upload = null;
        _photoInvalid();
        return null;
      }
      // E5: giữ ảnh trên màn hình; khi lưu hồ sơ thì lưu không kèm ảnh, báo MSG-05-11
      state = state.copyWith(photoUploading: false, photoUploadFailed: true);
      return null;
    }
  }

  void _photoInvalid() => showMsgToast(MsgCode.MSG_05_08);

  /// AC-08: bấm "Tiếp tục".
  Future<ProfileSubmitEffect> submit(String rawName) async {
    if (state.isSubmitting) return const ProfileNoEffect();

    // V-01 tới V-10, E1: hiện lỗi dưới mọi ô có vấn đề cùng lúc, không gửi lên máy chủ
    final nameCode = displayNameError(rawName);
    final birthCheck = checkBirthDate(state.birthDate, toVietnamTime(DateTime.now()));
    final birthError = switch (birthCheck) {
      BirthDateCheck.missing => msgBody(MsgCode.MSG_05_05),
      BirthDateCheck.invalid => msgBody(MsgCode.MSG_05_06),
      // E7: ô ngày sinh báo lỗi bằng tiêu đề của MSG-05-13
      BirthDateCheck.underage => msgInfo(MsgCode.MSG_05_13).title,
      BirthDateCheck.ok => null,
    };
    final next = state.copyWith(
      nameError: nameCode == null ? null : msgBody(nameCode),
      birthDateError: birthError,
      genderError: state.gender == null ? msgBody(MsgCode.MSG_05_12) : null,
      cityError: state.cityId == null ? msgBody(MsgCode.MSG_05_07) : null,
    );
    final errorFields = [
      if (next.nameError != null) ProfileField.name,
      if (next.birthDateError != null) ProfileField.birthDate,
      if (next.genderError != null) ProfileField.gender,
      if (next.cityError != null) ProfileField.city,
    ];
    if (errorFields.isNotEmpty) {
      state = next;
      _trackSubmit(
        birthCheck == BirthDateCheck.underage ? 'underage' : 'validation_error',
        errorFields,
      );
      // V-10: chưa đủ 16 tuổi thì hiện popup để người dùng kiểm tra lại
      return birthCheck == BirthDateCheck.underage
          ? const ProfileUnderage()
          : ProfileFieldError(errorFields.first);
    }

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final photoKey = await _awaitPhoto();
      final photoFailed = state.photo != null && photoKey == null;
      final request = CompleteProfileRequest(
        displayName: normalizeDisplayName(rawName),
        birthDate: isoDate(state.birthDate!),
        gender: state.gender!,
        mainCityId: state.cityId!,
        avatarAction: photoKey != null
            ? AvatarAction.set
            : (state.remoteAvatarRemoved ? AvatarAction.remove : AvatarAction.keep),
        avatarKey: photoKey,
      );
      await guardApi(() => _api.completeProfile(request));
      _profileCompleted();
      return ProfileSaved(photoFailed: photoFailed);
    } on AppFailure catch (f) {
      return _handleSubmitFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  /// Hồ sơ đã có trên máy chủ: APP-07 không đưa về APP-05 nữa (APP-07 A9).
  void _profileCompleted() {
    _trackSubmit('success', const []);
    // Chưa kiểm tra phiên lần nào (vừa đăng nhập) thì không cần tạo ra để đánh dấu
    if (ref.read(sessionCheckProvider.exists)) {
      ref.read(sessionCheckProvider.notifier).markProfileCompleted();
    }
  }

  /// Chờ ảnh đang tải lên tối đa [photoWaitLimit]; quá thời gian thì lưu không kèm ảnh (E5).
  Future<String?> _awaitPhoto() async {
    if (state.photo == null) return null;
    if (state.photoKey != null) return state.photoKey;
    final upload = _upload;
    if (upload == null) return null;
    return await upload.timeout(photoWaitLimit, onTimeout: () => null);
  }

  ProfileSubmitEffect _handleSubmitFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E6: banner MSG-05-10 (dùng MSG-47-01), giữ nguyên thông tin đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      _trackSubmit('network_error', const []);
      return const ProfileNoEffect();
    }
    final message = f.message;
    switch (f.msgCode) {
      case MsgCode.MSG_05_01:
      case MsgCode.MSG_05_02:
      case MsgCode.MSG_05_03:
      case MsgCode.MSG_05_04:
        state = state.copyWith(nameError: message);
        _trackSubmit('validation_error', const [ProfileField.name]);
        return const ProfileFieldError(ProfileField.name);
      case MsgCode.MSG_05_05:
      case MsgCode.MSG_05_06:
        state = state.copyWith(birthDateError: message);
        _trackSubmit('validation_error', const [ProfileField.birthDate]);
        return const ProfileFieldError(ProfileField.birthDate);
      case MsgCode.MSG_05_13:
        // E8: máy chủ tính lại tuổi (BR-11)
        state = state.copyWith(birthDateError: msgInfo(MsgCode.MSG_05_13).title);
        _trackSubmit('underage', const [ProfileField.birthDate]);
        return const ProfileUnderage();
      case MsgCode.MSG_05_12:
        state = state.copyWith(genderError: message);
        _trackSubmit('validation_error', const [ProfileField.gender]);
        return const ProfileFieldError(ProfileField.gender);
      case MsgCode.MSG_05_07:
        state = state.copyWith(cityError: message);
        _trackSubmit('validation_error', const [ProfileField.city]);
        return const ProfileFieldError(ProfileField.city);
    }
    if (f.statusCode == 409) {
      // Hồ sơ đã hoàn tất ở lần trước (vd mất mạng sau khi máy chủ đã lưu)
      _profileCompleted();
      return const ProfileAlreadyCompleted();
    }
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    _trackSubmit('server_error', const []);
    return const ProfileNoEffect();
  }

  /// Sự kiện `profile_submit` (mục 12): kết quả, các ô lỗi, có ảnh hay không.
  void _trackSubmit(String result, List<ProfileField> errorFields) =>
      _analytics.track('profile_submit', {
        'result': result,
        'errorFields': errorFields.map((f) => f.name).join(','),
        'hasPhoto': state.hasAvatar,
      });
}

/// Toast theo mã MSG (tông cảnh báo cho MSG loại "Lỗi", thông tin cho loại khác).
void showMsgToast(String code) {
  final info = msgInfo(code);
  showGtToast(info.body, tone: info.type == 'Lỗi' ? GtTone.warning : GtTone.info);
}
