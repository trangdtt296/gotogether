package vn.gotogether.groups.service;

import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.MyGroupRepository;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;

/**
 * Thông báo hoạt động nhóm (APP-39 BR-01). Người vừa thao tác không nhận thông báo về việc đó.
 * Người không ở trong nhóm không mở được APP-15 nên chuyển về APP-11.
 */
@Component
@RequiredArgsConstructor
class GroupNotifier {

  private static final String MY_GROUPS = "/groups";

  private final NotificationApi notifications;
  private final GroupManageRepository repository;
  private final MyGroupRepository myGroups;

  /** Báo trưởng nhóm có người xin vào. */
  void requested(long groupId, long requesterId) {
    var message = named("MSG-39-05", groupId, requesterId);
    myGroups.findMembers(groupId).stream()
        .filter(m -> m.leader())
        .forEach(m -> send(m.userId(), message, group(groupId) + "/manage"));
  }

  /** Gọi sau khi người mới đã vào nhóm. */
  void approved(long groupId, long newMemberId, long approverId) {
    send(newMemberId, ofGroup("MSG-39-06", groupId), group(groupId));
    var joined = named("MSG-39-07", groupId, newMemberId);
    others(groupId, newMemberId, approverId, joined);
  }

  /** MSG-14-10: yêu cầu bị từ chối hoặc hết hạn. */
  void declined(long userId, String groupName) {
    send(userId, new Message("MSG-14-10", Map.of("tên nhóm", groupName)), MY_GROUPS);
  }

  /** Gọi sau khi người rời đã ra khỏi nhóm. */
  void left(long groupId, long userId) {
    others(groupId, userId, userId, named("MSG-39-08", groupId, userId));
  }

  void removed(long groupId, long userId) {
    send(userId, ofGroup("MSG-39-09", groupId), MY_GROUPS);
  }

  /** Gọi trước khi giải tán, lúc danh sách thành viên còn đủ. */
  void dissolving(long groupId, long leaderId) {
    var message = ofGroup("MSG-39-10", groupId);
    myGroups.findMembers(groupId).stream()
        .filter(m -> m.userId() != leaderId)
        .forEach(m -> send(m.userId(), message, MY_GROUPS));
  }

  void becameLeader(long groupId, long userId) {
    send(userId, ofGroup("MSG-39-11", groupId), group(groupId) + "/manage");
  }

  /** ADM-17 A1: luôn gửi, không tắt được (APP-39 BR-05). */
  void renamedByAdmin(long groupId, String before, String after) {
    toLeader(groupId, new Message("MSG-39-13", Map.of("tên cũ", before, "tên mới", after)));
  }

  /** ADM-17 A1: luôn gửi, không tắt được (APP-39 BR-05). */
  void avatarHiddenByAdmin(long groupId) {
    toLeader(groupId, ofGroup("MSG-39-14", groupId));
  }

  private void toLeader(long groupId, Message message) {
    myGroups.findMembers(groupId).stream()
        .filter(m -> m.leader())
        .forEach(
            m ->
                notifications.send(
                    m.userId(), Category.ALWAYS, message, group(groupId) + "/manage"));
  }

  private void others(long groupId, long exceptA, long exceptB, Message message) {
    myGroups.findMembers(groupId).stream()
        .filter(m -> m.userId() != exceptA && m.userId() != exceptB)
        .forEach(m -> send(m.userId(), message, group(groupId)));
  }

  private Message ofGroup(String code, long groupId) {
    return new Message(code, Map.of("tên nhóm", repository.groupName(groupId)));
  }

  private Message named(String code, long groupId, long userId) {
    return new Message(
        code,
        Map.of("tên", repository.userName(userId), "tên nhóm", repository.groupName(groupId)));
  }

  private static String group(long groupId) {
    return "/groups/" + groupId;
  }

  private void send(long userId, Message message, String route) {
    notifications.send(userId, Category.GROUP_ACTIVITY, message, route);
  }
}
