import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'legal_api.g.dart';

/// API Điều khoản / Chính sách (contracts/openapi, tag "App – Điều khoản").
@RestApi()
abstract class LegalApi {
  factory LegalApi(Dio dio, {String? baseUrl}) = _LegalApi;

  /// Phiên bản đang hiệu lực (ADM-26), không cần đăng nhập (QĐ-73).
  @GET('/public/legal-documents/{type}')
  Future<LegalDocument> current(@Path('type') String type);
}

@riverpod
LegalApi legalApi(Ref ref) => LegalApi(ref.watch(dioProvider));

/// Văn bản đang hiệu lực theo loại; lỗi là `AppFailure` để màn hình hiện đúng thông báo.
@riverpod
Future<LegalDocument> currentLegalDocument(Ref ref, LegalDocumentType type) =>
    guardApi(() => ref.read(legalApiProvider).current(type.apiValue));
