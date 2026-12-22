package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.dto.response.GroupDetailResponse;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.MyGroupRepository;
import vn.gotogether.leaderboard.api.GroupProgressApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;

/** Trang chung của nhóm (APP-15). */
@Service
@RequiredArgsConstructor
public class GroupDetailService {

  private final MyGroupRepository groups;
  private final GroupProgressApi progress;
  private final CityApi cities;
  private final SystemParameterApi parameters;
  private final FileStorage storage;
  private final GroupManageRepository manage;
  private final Clock clock;

  @Transactional
  public GroupDetailResponse detail(long userId, long groupId) {
    // APP-15 V-01, E1: đã bị xóa khỏi nhóm hoặc nhóm đã giải tán
    var group =
        groups.findActive(userId).stream()
            .filter(g -> g.id() == groupId)
            .findFirst()
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_15_01, HttpStatus.NOT_FOUND));
    var stats = progress.currentProgress(List.of(groupId)).get(groupId);
    String cityName =
        cities.list().stream()
            .filter(c -> c.id() == group.cityId())
            .map(CityApi.CitySummary::name)
            .findFirst()
            .orElse("");
    List<GroupDetailResponse.Member> members =
        groups.findMembers(groupId).stream()
            .map(
                m ->
                    new GroupDetailResponse.Member(
                        m.name(),
                        AvatarUrls.view(storage, m.avatar()),
                        m.leader(),
                        m.userId() == userId))
            .toList();
    return new GroupDetailResponse(
        group.id(),
        group.name(),
        AvatarUrls.view(storage, group.avatarKey()),
        group.cityId(),
        cityName,
        parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        group.leader(),
        stats.weekCompletedCount(),
        stats.seasonPoints(),
        stats.rank(),
        members,
        // APP-14 bước 6: người vừa được duyệt thấy MSG-14-01 đúng 1 lần
        manage.markWelcomed(groupId, userId, Instant.now(clock)));
  }
}
