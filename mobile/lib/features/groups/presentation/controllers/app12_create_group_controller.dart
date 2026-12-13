import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart'
    show showMsgToast;
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app12_create_group_controller.freezed.dart';
part 'app12_create_group_controller.g.dart';

/// BR-01: độ dài tên nhóm.
const groupNameMinLength = 2;
const groupNameMaxLength = 30;

@freezed
abstract class App12State with _$App12State {
  const factory App12State({
    CreateGroupOptions? options,
    int? cityId,

    /// Thành phố đã có nhóm mà người dùng đồng ý rời nhóm cũ để tạo nhóm mới (A2).
    OccupiedCity? replacing,

    /// Ảnh đã cắt vuông, nén (BR-02); tải lên khi bấm "Tạo nhóm".
    Uint8List? photo,
    String? nameError,
    String? cityError,
    @Default(false) bool isSubmitting,

    /// Đã tạo xong: cho thoát màn hình mà không hỏi bỏ thay đổi.
    @Default(false) bool created,
    ErrorBanner? banner,
  }) = _App12State;
}

/// Kết quả chọn ảnh mà màn hình phải xử lý tiếp.
enum GroupPhotoOutcome { done, permissionDenied }

/// APP-12 Tạo nhóm.
@riverpod
class App12CreateGroupController extends _$App12CreateGroupController {
  @override
  App12State build() {
    unawaited(Future.microtask(load));
    return const App12State();
  }

  GroupsApi get _api => ref.read(groupsApiProvider);

  Future<void> load() async {
    state = state.copyWith(banner: null);
    try {
      final options = await guardApi(_api.getCreateOptions);
      final mainCityId = await _mainCityId();
      if (!ref.mounted) return;
      final free = options.freeCities.map((c) => c.id).toList();
      // Mặc định: thành phố đang xem, rồi thành phố chính nếu còn trống, không thì thành phố trống
      // đầu tiên
      final viewed = ref.read(viewedCityProvider);
      final preferred = free.contains(viewed)
          ? viewed
          : (free.contains(mainCityId) ? mainCityId : free.firstOrNull);
      state = state.copyWith(
        options: options,
        cityId: free.contains(state.cityId) || state.replacing != null ? state.cityId : preferred,
      );
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(banner: ErrorBanner.fromError(e));
    }
  }

  /// Chỉ để chọn sẵn thành phố, lỗi thì bỏ qua.
  Future<int?> _mainCityId() async {
    try {
      return (await guardApi(ref.read(profileApiProvider).getProfile)).mainCityId;
    } on AppFailure {
      return null;
    }
  }

  /// AC-02: gõ tên thì ẩn lỗi.
  void onNameChanged() {
    if (state.nameError != null) state = state.copyWith(nameError: null);
  }

  /// AC-05. Chọn thành phố còn trống thì thôi rời nhóm cũ.
  void selectCity(int cityId) => state = state.copyWith(
    cityId: cityId,
    cityError: null,
    replacing: state.replacing?.id == cityId ? state.replacing : null,
  );

  /// A2: đã bấm "Rời và tạo mới" ở MSG-12-09. Nhóm cũ chỉ bị rời khi tạo nhóm thành công.
  void replaceGroupIn(OccupiedCity city) =>
      state = state.copyWith(cityId: city.id, replacing: city, cityError: null);

  Future<GroupPhotoOutcome> pickPhoto(AvatarSource source) async {
    final result = await ref.read(avatarPickerProvider).pick(source);
    if (!ref.mounted) return GroupPhotoOutcome.done;
    switch (result) {
      case AvatarPickCancelled():
        break;
      case AvatarPermissionDenied():
        return GroupPhotoOutcome.permissionDenied;
      case AvatarInvalid():
        showMsgToast(MsgCode.MSG_12_06); // V-04
      case AvatarPicked(:final jpegBytes):
        state = state.copyWith(photo: jpegBytes);
    }
    return GroupPhotoOutcome.done;
  }

  void removePhoto() => state = state.copyWith(photo: null);

  /// AC-03. Trả id nhóm vừa tạo, `null` khi chưa tạo được.
  Future<int?> submit(String rawName) async {
    final options = state.options;
    if (state.isSubmitting || options == null) return null;
    final name = rawName.trim();
    final length = name.runes.length;
    final nameCode = name.isEmpty
        ? MsgCode.MSG_12_01
        : (length < groupNameMinLength || length > groupNameMaxLength ? MsgCode.MSG_12_02 : null);
    final cityId = state.cityId;
    state = state.copyWith(
      nameError: nameCode == null ? null : msgBody(nameCode),
      cityError: cityId == null ? msgBody(MsgCode.MSG_12_10) : null,
    );
    if (nameCode != null || cityId == null) return null;

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final photo = state.photo;
      final avatarKey = photo == null ? null : await _upload(photo);
      final leaving = state.replacing;
      final group = await guardApi(
        () => _api.createGroup(
          CreateGroupRequest(
            name: name,
            cityId: cityId,
            avatarKey: avatarKey,
            leaveGroupId: leaving?.groupId,
          ),
        ),
      );
      // Mục 12: group_create
      ref.read(analyticsTrackerProvider).track('group_create', {
        'city_id': cityId,
        'has_image': avatarKey != null,
        'group_count': options.occupiedCities.length + (leaving == null ? 1 : 0),
        'left_old_group': leaving != null,
      });
      // E3: nhóm đã tạo nhưng ảnh chưa lên được
      if (photo != null && avatarKey == null) showMsgToast(MsgCode.MSG_12_08);
      state = state.copyWith(created: true);
      return group.id;
    } on AppFailure catch (f) {
      _handleFailure(f);
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  /// `null` khi tải lỗi: vẫn tạo nhóm không kèm ảnh (E3).
  Future<String?> _upload(Uint8List bytes) async {
    try {
      final file = MultipartFile.fromBytes(
        bytes,
        filename: 'group.jpg',
        contentType: DioMediaType('image', 'jpeg'),
      );
      return (await guardApi(() => _api.uploadGroupAvatar(file))).avatarKey;
    } on AppFailure {
      return null;
    }
  }

  void _handleFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E4: MSG-12-04 (dùng MSG-47-01), giữ nội dung đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      return;
    }
    switch (f.msgCode) {
      case MsgCode.MSG_12_01:
      case MsgCode.MSG_12_02:
      case MsgCode.MSG_12_03:
        state = state.copyWith(nameError: f.message);
        return;
      case MsgCode.MSG_12_10:
        state = state.copyWith(cityError: f.message, cityId: null, replacing: null);
        unawaited(load());
        return;
    }
    // Hết lượt đổi nhóm trong tuần, trưởng nhóm cũ chưa chuyển quyền: hiện detail của máy chủ
    final detail = f.clientErrorDetail;
    if (detail != null) {
      state = state.copyWith(cityError: detail);
      return;
    }
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
  }
}
