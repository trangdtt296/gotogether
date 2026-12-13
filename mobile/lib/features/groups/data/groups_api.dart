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

  /// Thành phố còn trống và đã có nhóm (APP-12 BR-07, A2).
  @GET('/app/groups/create-options')
  Future<CreateGroupOptions> getCreateOptions();

  /// Tải ảnh nhóm đã cắt vuông, nén (APP-12 BR-02).
  @POST('/app/groups/avatar')
  @MultiPart()
  Future<GroupAvatarUpload> uploadGroupAvatar(@Part(name: 'file') MultipartFile file);

  /// Trang chung của nhóm (APP-15).
  @GET('/app/groups/{groupId}')
  Future<GroupDetail> getDetail(@Path() int groupId);

  /// Quản lý nhóm (APP-16).
  @GET('/app/groups/{groupId}/manage')
  Future<GroupManage> getManage(@Path() int groupId);

  @PUT('/app/groups/{groupId}/name')
  Future<void> renameGroup(@Path() int groupId, @Body() RenameGroupRequest body);

  @PUT('/app/groups/{groupId}/avatar')
  Future<void> changeAvatar(@Path() int groupId, @Body() GroupAvatarUpload body);

  @PUT('/app/groups/{groupId}/leader')
  Future<void> transferLeader(@Path() int groupId, @Body() SuccessorRequest body);

  @DELETE('/app/groups/{groupId}/members/{userId}')
  Future<void> removeMember(@Path() int groupId, @Path() int userId);

  @POST('/app/groups/{groupId}/leave')
  Future<void> leaveGroup(@Path() int groupId, @Body() SuccessorRequest body);

  @DELETE('/app/groups/{groupId}')
  Future<void> dissolveGroup(@Path() int groupId);

  @POST('/app/groups/{groupId}/join-requests/{requestId}/approve')
  Future<void> approveRequest(@Path() int groupId, @Path() int requestId);

  @POST('/app/groups/{groupId}/join-requests/{requestId}/reject')
  Future<void> rejectRequest(@Path() int groupId, @Path() int requestId);

  /// Mã mời (APP-13).
  @GET('/app/groups/{groupId}/invite')
  Future<GroupInvite> getInvite(@Path() int groupId);

  /// Xem trước nhóm theo mã (APP-14 AC-02).
  @POST('/app/groups/join-preview')
  Future<GroupPreview> previewJoin(@Body() JoinGroupRequest body);

  /// Gửi yêu cầu tham gia (APP-14 AC-01).
  @POST('/app/groups/join-requests')
  Future<GroupPreview> requestJoin(@Body() JoinGroupRequest body);

  /// Tạo nhóm (APP-12 AC-03).
  @POST('/app/groups')
  Future<CreatedGroup> createGroup(@Body() CreateGroupRequest body);
}

@riverpod
GroupsApi groupsApi(Ref ref) => GroupsApi(ref.watch(dioProvider));

/// Danh sách nhóm của APP-11. Tự hủy khi rời tab nên mỗi lần mở tab lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<MyGroups> myGroups(Ref ref) => guardApi(ref.watch(groupsApiProvider).getMyGroups);

/// APP-13: mỗi lần mở lấy lại từ máy chủ (QĐ-15, QĐ-16).
@riverpod
Future<GroupInvite> groupInvite(Ref ref, int groupId) =>
    guardApi(() => ref.watch(groupsApiProvider).getInvite(groupId));

/// APP-15: mỗi lần mở lấy lại từ máy chủ (QĐ-15, QĐ-16).
@riverpod
Future<GroupDetail> groupDetail(Ref ref, int groupId) =>
    guardApi(() => ref.watch(groupsApiProvider).getDetail(groupId));

/// APP-16: mỗi lần mở và sau mỗi thao tác lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<GroupManage> groupManage(Ref ref, int groupId) =>
    guardApi(() => ref.watch(groupsApiProvider).getManage(groupId));
