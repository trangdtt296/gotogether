import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_api.g.dart';

/// API hồ sơ và danh mục thành phố (contracts/openapi, tag "App – Hồ sơ", "App – Thành phố").
@RestApi()
abstract class ProfileApi {
  factory ProfileApi(Dio dio, {String? baseUrl}) = _ProfileApi;

  /// Hồ sơ hiện tại, kèm tên và ảnh điền sẵn từ Google (APP-05 BR-06, A2).
  @GET('/app/me/profile')
  Future<Profile> getProfile();

  /// Lưu hồ sơ ở lần đăng nhập đầu (APP-05 AC-08).
  @PUT('/app/me/profile')
  Future<Profile> completeProfile(@Body() CompleteProfileRequest body);

  /// Tải ảnh đại diện đã cắt vuông, nén lên ngay khi chọn (APP-05 A1, BR-05).
  @POST('/app/me/avatar')
  @MultiPart()
  Future<AvatarUpload> uploadAvatar(@Part(name: 'file') MultipartFile file);

  /// Thành phố đang hoạt động, theo thứ tự hiển thị (APP-05 BR-04).
  @GET('/app/cities')
  Future<List<City>> listCities();
}

@riverpod
ProfileApi profileApi(Ref ref) => ProfileApi(ref.watch(dioProvider));
