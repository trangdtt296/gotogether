import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_models.freezed.dart';
part 'profile_models.g.dart';

/// Giới tính (APP-05 BR-10). Thứ tự khai báo = thứ tự nút trên màn hình.
enum Gender {
  @JsonValue('MALE')
  male('Nam'),
  @JsonValue('FEMALE')
  female('Nữ'),
  @JsonValue('OTHER')
  other('Khác'),

  /// "Không nói": lựa chọn hợp lệ cho người không muốn tiết lộ.
  @JsonValue('UNDISCLOSED')
  undisclosed('Không nói');

  Gender(this.label);

  final String label;
}

/// Cách đăng ký tài khoản (sự kiện `profile_view`, mục 12 của APP-05).
enum SignupMethod {
  @JsonValue('EMAIL_PASSWORD')
  emailPassword('email_password'),
  @JsonValue('GOOGLE')
  google('google'),
  @JsonValue('APPLE')
  apple('apple');

  SignupMethod(this.analyticsValue);

  final String analyticsValue;
}

/// Cách xử lý ảnh đại diện khi lưu hồ sơ (A1 của APP-05).
enum AvatarAction {
  /// Giữ ảnh hiện có (ảnh Google điền sẵn, hoặc chưa có ảnh).
  @JsonValue('KEEP')
  keep,
  @JsonValue('REMOVE')
  remove,

  /// Dùng ảnh vừa tải lên (kèm `avatarKey`).
  @JsonValue('SET')
  set,
}

/// Thành phố đang hoạt động (`GET /app/cities`, ADM-18).
@freezed
abstract class City with _$City {
  const factory City({
    required int id,
    required String code,
    required String name,
    required String shortName,
  }) = _City;

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json);
}

/// Hồ sơ của người đang đăng nhập (`GET /app/me/profile`).
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    String? displayName,

    /// Ảnh Google điền sẵn (BR-06) hoặc ảnh đã tải lên khi kho ảnh có CDN.
    String? avatarUrl,
    @Default(false) bool hasAvatar,

    /// `yyyy-MM-dd`.
    String? birthDate,
    Gender? gender,
    int? mainCityId,
    @Default(SignupMethod.emailPassword) SignupMethod signupMethod,
    @Default(false) bool profileCompleted,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);
}

/// `PUT /app/me/profile` (APP-05 AC-08). Máy chủ kiểm tra lại mọi ô.
@freezed
abstract class CompleteProfileRequest with _$CompleteProfileRequest {
  const factory CompleteProfileRequest({
    required String displayName,

    /// `yyyy-MM-dd`.
    required String birthDate,
    required Gender gender,
    required int mainCityId,
    required AvatarAction avatarAction,
    String? avatarKey,
  }) = _CompleteProfileRequest;

  factory CompleteProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$CompleteProfileRequestFromJson(json);
}

/// `POST /app/me/avatar`: khóa ảnh vừa tải lên, gắn vào hồ sơ khi lưu.
@freezed
abstract class AvatarUpload with _$AvatarUpload {
  const factory AvatarUpload({required String avatarKey}) = _AvatarUpload;

  factory AvatarUpload.fromJson(Map<String, dynamic> json) => _$AvatarUploadFromJson(json);
}

/// `GET /app/me/overview`: nội dung tab "Hồ sơ" (APP-40). Không có ngày sinh, giới tính (BR-01).
@freezed
abstract class MeOverview with _$MeOverview {
  const factory MeOverview({
    /// Thời điểm tạo tài khoản (UTC).
    required DateTime joinedAt,
    String? displayName,
    String? avatarUrl,
    String? cityName,
    @Default(0) int stampCount,
    @Default(0) int groupCount,
    @Default(0) int badgeCount,
  }) = _MeOverview;

  factory MeOverview.fromJson(Map<String, dynamic> json) => _$MeOverviewFromJson(json);
}

/// `PATCH /app/me/profile` (APP-41): sửa tên, giới tính, thành phố, ảnh. Không có ngày sinh (BR-04).
@freezed
abstract class UpdateProfileRequest with _$UpdateProfileRequest {
  const factory UpdateProfileRequest({
    required String displayName,
    required Gender gender,
    required int mainCityId,
    required AvatarAction avatarAction,
    String? avatarKey,
  }) = _UpdateProfileRequest;

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileRequestFromJson(json);
}
