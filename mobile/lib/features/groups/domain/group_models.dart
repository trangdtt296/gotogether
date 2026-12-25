import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_models.freezed.dart';
part 'group_models.g.dart';

/// Tab "Nhóm" (APP-11, mục 10): không lưu trên máy (QĐ-15).
@freezed
abstract class MyGroups with _$MyGroups {
  const factory MyGroups({
    /// BR-05, ADM-22: giới hạn thành viên đọc từ máy chủ, không ghi cứng.
    required int minMembers,
    required int maxMembers,

    /// Đã xếp theo hoạt động gần nhất (BR-02).
    required List<MyGroup> groups,

    /// Yêu cầu vào nhóm đang chờ trưởng nhóm duyệt (APP-14 bước 5).
    @Default(<PendingRequest>[]) List<PendingRequest> pendingRequests,

    /// Nhóm đã bị trưởng nhóm giải tán khi người này còn ở trong (APP-46 E2).
    @Default(<int>[]) List<int> dissolvedGroupIds,
  }) = _MyGroups;

  factory MyGroups.fromJson(Map<String, dynamic> json) => _$MyGroupsFromJson(json);
}

/// Một thẻ nhóm (BR-03).
@freezed
abstract class MyGroup with _$MyGroup {
  const factory MyGroup({
    required int id,
    required String name,
    required int cityId,
    required String cityName,
    required int memberCount,
    required bool leader,
    required int weekCompletedCount,
    required int seasonPoints,
    String? avatarUrl,

    /// `null`: chưa xếp hạng (BR-04).
    int? rank,
  }) = _MyGroup;

  factory MyGroup.fromJson(Map<String, dynamic> json) => _$MyGroupFromJson(json);
}

/// Nội dung màn Mời thành viên (APP-13).
@freezed
abstract class GroupInvite with _$GroupInvite {
  const factory GroupInvite({
    required int id,
    required String name,
    required int memberCount,
    required int maxMembers,
    required bool leader,

    /// Mã 6 ký tự, cố định (BR-01).
    required String inviteCode,
    String? avatarUrl,
  }) = _GroupInvite;

  const GroupInvite._();

  factory GroupInvite.fromJson(Map<String, dynamic> json) => _$GroupInviteFromJson(json);

  /// Đủ người thì tạm ngừng nhận (BR-06).
  bool get full => memberCount >= maxMembers;
}

/// Dữ liệu của màn Tạo nhóm (APP-12).
@freezed
abstract class CreateGroupOptions with _$CreateGroupOptions {
  const factory CreateGroupOptions({
    required int minMembers,
    required int maxMembers,

    /// Thành phố chưa có nhóm (BR-07).
    required List<FreeCity> freeCities,

    /// Thành phố đã có nhóm (A2).
    required List<OccupiedCity> occupiedCities,
  }) = _CreateGroupOptions;

  factory CreateGroupOptions.fromJson(Map<String, dynamic> json) =>
      _$CreateGroupOptionsFromJson(json);
}

@freezed
abstract class FreeCity with _$FreeCity {
  const factory FreeCity({required int id, required String name}) = _FreeCity;

  factory FreeCity.fromJson(Map<String, dynamic> json) => _$FreeCityFromJson(json);
}

@freezed
abstract class OccupiedCity with _$OccupiedCity {
  const factory OccupiedCity({
    required int id,
    required String name,
    required int groupId,
    required String groupName,
  }) = _OccupiedCity;

  factory OccupiedCity.fromJson(Map<String, dynamic> json) => _$OccupiedCityFromJson(json);
}

@freezed
abstract class GroupAvatarUpload with _$GroupAvatarUpload {
  const factory GroupAvatarUpload({required String avatarKey}) = _GroupAvatarUpload;

  factory GroupAvatarUpload.fromJson(Map<String, dynamic> json) =>
      _$GroupAvatarUploadFromJson(json);
}

@freezed
abstract class CreateGroupRequest with _$CreateGroupRequest {
  const factory CreateGroupRequest({
    required String name,
    required int cityId,
    String? avatarKey,

    /// Nhóm cũ đã đồng ý rời.
    int? leaveGroupId,
  }) = _CreateGroupRequest;

  factory CreateGroupRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateGroupRequestFromJson(json);
}

@freezed
abstract class CreatedGroup with _$CreatedGroup {
  const factory CreatedGroup({
    required int id,
    required String name,
    required int cityId,
    required String inviteCode,
  }) = _CreatedGroup;

  factory CreatedGroup.fromJson(Map<String, dynamic> json) => _$CreatedGroupFromJson(json);
}

@freezed
abstract class PendingRequest with _$PendingRequest {
  const factory PendingRequest({
    required int groupId,
    required String groupName,
    required String cityName,
    required int memberCount,
    String? avatarUrl,
  }) = _PendingRequest;

  factory PendingRequest.fromJson(Map<String, dynamic> json) => _$PendingRequestFromJson(json);
}

/// Thẻ nhóm ở màn Tham gia nhóm (APP-14); không có danh sách thành viên (QĐ-38).
@freezed
abstract class GroupPreview with _$GroupPreview {
  const factory GroupPreview({
    required int id,
    required String name,
    required int memberCount,
    required int cityId,
    required String cityName,
    required String leaderName,
    required bool alreadyMember,
    String? avatarUrl,

    /// Nhóm khác đang ở trong cùng thành phố (A4).
    CurrentGroup? currentGroup,
  }) = _GroupPreview;

  factory GroupPreview.fromJson(Map<String, dynamic> json) => _$GroupPreviewFromJson(json);
}

@freezed
abstract class CurrentGroup with _$CurrentGroup {
  const factory CurrentGroup({required int id, required String name}) = _CurrentGroup;

  factory CurrentGroup.fromJson(Map<String, dynamic> json) => _$CurrentGroupFromJson(json);
}

@freezed
abstract class JoinGroupRequest with _$JoinGroupRequest {
  const factory JoinGroupRequest({
    required String code,
    String? deviceId,

    /// Nhóm cũ đã đồng ý rời ở MSG-14-07.
    int? leaveGroupId,

    /// A4: người nhận quyền trưởng nhóm ở nhóm cũ.
    int? successorId,
  }) = _JoinGroupRequest;

  factory JoinGroupRequest.fromJson(Map<String, dynamic> json) => _$JoinGroupRequestFromJson(json);
}

/// Trang chung của nhóm (APP-15).
@freezed
abstract class GroupDetail with _$GroupDetail {
  const factory GroupDetail({
    required int id,
    required String name,
    required int cityId,
    required String cityName,
    required int minMembers,
    required int maxMembers,
    required bool leader,
    required int weekCompletedCount,
    required int seasonPoints,

    /// Đã xếp sẵn: trưởng nhóm đứng đầu (BR-01).
    required List<GroupMember> members,
    String? avatarUrl,

    /// `null`: chưa xếp hạng.
    int? rank,

    /// Lần đầu mở sau khi được duyệt: hiện MSG-14-01.
    @Default(false) bool justJoined,
  }) = _GroupDetail;

  const GroupDetail._();

  factory GroupDetail.fromJson(Map<String, dynamic> json) => _$GroupDetailFromJson(json);

  /// A1: chưa đủ người để làm nhiệm vụ.
  bool get needsMembers => members.length < minMembers;
}

@freezed
abstract class GroupMember with _$GroupMember {
  const factory GroupMember({
    required String name,
    required bool leader,
    required bool me,
    String? avatarUrl,
  }) = _GroupMember;

  factory GroupMember.fromJson(Map<String, dynamic> json) => _$GroupMemberFromJson(json);
}

/// Màn Quản lý nhóm (APP-16).
@freezed
abstract class GroupManage with _$GroupManage {
  const factory GroupManage({
    required int id,
    required String name,
    required int maxMembers,
    required bool leader,

    /// Trưởng nhóm đứng đầu.
    required List<ManagedMember> members,

    /// Chỉ trưởng nhóm có (BR-01).
    required List<JoinRequestItem> requests,
    String? avatarUrl,
  }) = _GroupManage;

  const GroupManage._();

  factory GroupManage.fromJson(Map<String, dynamic> json) => _$GroupManageFromJson(json);

  List<ManagedMember> get others => [
    for (final m in members)
      if (!m.me) m,
  ];
}

@freezed
abstract class ManagedMember with _$ManagedMember {
  const factory ManagedMember({
    required int userId,
    required String name,
    required bool leader,
    required bool me,
    String? avatarUrl,
  }) = _ManagedMember;

  factory ManagedMember.fromJson(Map<String, dynamic> json) => _$ManagedMemberFromJson(json);
}

@freezed
abstract class JoinRequestItem with _$JoinRequestItem {
  const factory JoinRequestItem({
    required int id,
    required String name,
    required DateTime requestedAt,
    required bool wasRemovedBefore,
    String? avatarUrl,
  }) = _JoinRequestItem;

  factory JoinRequestItem.fromJson(Map<String, dynamic> json) => _$JoinRequestItemFromJson(json);
}

@freezed
abstract class RenameGroupRequest with _$RenameGroupRequest {
  const factory RenameGroupRequest({required String name}) = _RenameGroupRequest;

  factory RenameGroupRequest.fromJson(Map<String, dynamic> json) =>
      _$RenameGroupRequestFromJson(json);
}

@freezed
abstract class SuccessorRequest with _$SuccessorRequest {
  const factory SuccessorRequest({int? userId}) = _SuccessorRequest;

  factory SuccessorRequest.fromJson(Map<String, dynamic> json) => _$SuccessorRequestFromJson(json);
}
