package vn.gotogether.groups.service;

import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;

/**
 * MSG-14-10: yêu cầu vào nhóm bị từ chối hoặc hết hạn. Người gửi chưa ở trong nhóm nên mở APP-11.
 */
@Component
@RequiredArgsConstructor
class JoinRequestNotifier {

  private final NotificationApi notifications;

  void declined(long userId, String groupName) {
    notifications.send(
        userId,
        Category.GROUP_ACTIVITY,
        new Message("MSG-14-10", Map.of("tên nhóm", groupName)),
        "/groups");
  }
}
