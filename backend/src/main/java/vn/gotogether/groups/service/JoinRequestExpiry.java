package vn.gotogether.groups.service;

import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/**
 * APP-16 BR-10: yêu cầu quá hạn chờ duyệt thì tự hết hạn. Đóng lúc có người đọc hoặc xử lý yêu cầu,
 * không cần tác vụ chạy nền.
 */
@Service
@RequiredArgsConstructor
class JoinRequestExpiry {

  private final GroupManageRepository repository;
  private final SystemParameterApi parameters;
  private final JoinRequestNotifier notifier;

  @Transactional
  void expire(Instant now) {
    Duration ttl = Duration.ofDays(parameters.getInt(ParamKey.GROUP_JOIN_REQUEST_EXPIRE_DAYS));
    repository
        .expireRequests(now.minus(ttl), now)
        .forEach(r -> notifier.declined(r.userId(), r.groupName()));
  }
}
