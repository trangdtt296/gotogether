import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/notifications/domain/notification_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notifications_api.g.dart';

/// API Thông báo (contracts/openapi, tag "App – Thông báo").
@RestApi()
abstract class NotificationsApi {
  factory NotificationsApi(Dio dio, {String? baseUrl}) = _NotificationsApi;

  @GET('/app/me/notifications')
  Future<NotificationList> list({@Query('before') int? before});

  @POST('/app/me/notifications/{id}/read')
  Future<void> markRead(@Path('id') int id);

  @POST('/app/me/notifications/read-all')
  Future<void> markAllRead();
}

@Riverpod(keepAlive: true)
NotificationsApi notificationsApi(Ref ref) => NotificationsApi(ref.watch(dioProvider));
