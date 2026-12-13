import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'groups_api.g.dart';

/// API nhóm (contracts/openapi, tag "App – Nhóm").
@RestApi()
abstract class GroupsApi {
  factory GroupsApi(Dio dio, {String? baseUrl}) = _GroupsApi;

  /// Nhóm đang tham gia, kèm tiến độ tuần, điểm và hạng mùa (APP-11).
  @GET('/app/me/groups')
  Future<MyGroups> getMyGroups();
}

@riverpod
GroupsApi groupsApi(Ref ref) => GroupsApi(ref.watch(dioProvider));

/// Danh sách nhóm của APP-11. Tự hủy khi rời tab nên mỗi lần mở tab lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<MyGroups> myGroups(Ref ref) => guardApi(ref.watch(groupsApiProvider).getMyGroups);
