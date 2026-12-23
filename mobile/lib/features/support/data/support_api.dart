import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'support_api.g.dart';

/// E2: máy chủ không phản hồi trong 15 giây kể từ khi gửi xong ảnh. Tải ảnh lên chậm thì chờ tối đa
/// 60 giây.
final Options supportSubmitOptions = Options(
  receiveTimeout: const Duration(seconds: 15),
  sendTimeout: const Duration(seconds: 60),
);

/// API Hỗ trợ (contracts/openapi, tag "App – Hỗ trợ").
@RestApi()
abstract class SupportApi {
  factory SupportApi(Dio dio, {String? baseUrl}) = _SupportApi;

  @GET('/app/support-reports')
  Future<MySupportReports> getMine();

  @POST('/app/support-reports')
  @MultiPart()
  Future<SupportReportCreated> submit(
    @DioOptions() Options options, {
    @Part(name: 'requestId') required String requestId,
    @Part(name: 'category') required String category,
    @Part(name: 'description') required String description,
    @Part(name: 'appVersion') required String appVersion,
    @Part(name: 'photos') required List<MultipartFile> photos,
    @Part(name: 'osVersion') String? osVersion,
    @Part(name: 'deviceModel') String? deviceModel,
  });
}

@Riverpod(keepAlive: true)
SupportApi supportApi(Ref ref) => SupportApi(ref.watch(dioProvider));

/// "Báo cáo của tôi" (A3) và mã tài khoản ở dòng ghi chú (BR-05).
@riverpod
Future<MySupportReports> mySupportReports(Ref ref) =>
    guardApi(ref.watch(supportApiProvider).getMine);
