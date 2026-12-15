package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.dto.response.MyGroupsResponse;
import vn.gotogether.groups.repository.MyGroupRepository;
import vn.gotogether.groups.repository.MyGroupRepository.MyGroupRow;
import vn.gotogether.leaderboard.api.GroupProgressApi;
import vn.gotogether.leaderboard.api.GroupProgressApi.GroupProgress;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.storage.FileStorage;

/** Danh sách nhóm của người đang đăng nhập (APP-11). */
@Service
@RequiredArgsConstructor
public class MyGroupService implements GroupApi {

  private final MyGroupRepository groups;
  private final GroupProgressApi progress;
  private final CityApi cities;
  private final SystemParameterApi parameters;
  private final FileStorage storage;
  private final JoinRequestExpiry expiry;
  private final Clock clock;

  @Transactional
  public MyGroupsResponse list(long userId) {
    expiry.expire(Instant.now(clock));
    List<MyGroupRow> rows = groups.findActive(userId);
    Map<Long, GroupProgress> stats =
        progress.currentProgress(rows.stream().map(MyGroupRow::id).toList());
    Map<Long, String> cityNames =
        cities.list().stream()
            .collect(Collectors.toMap(CityApi.CitySummary::id, CityApi.CitySummary::name));
    Function<MyGroupRow, Instant> lastActivity =
        r -> {
          Instant done = stats.get(r.id()).lastCompletedAt();
          return done != null && done.isAfter(r.lastJoinedAt()) ? done : r.lastJoinedAt();
        };
    List<MyGroupsResponse.MyGroup> items =
        rows.stream()
            // BR-02: hoàn thành nhiệm vụ hoặc có người vào nhóm gần nhất thì đứng đầu
            .sorted(Comparator.comparing(lastActivity).reversed())
            .map(
                r -> {
                  GroupProgress p = stats.get(r.id());
                  return new MyGroupsResponse.MyGroup(
                      r.id(),
                      r.name(),
                      r.avatarKey() == null ? null : storage.publicUrl(r.avatarKey()).orElse(null),
                      r.cityId(),
                      cityNames.getOrDefault(r.cityId(), ""),
                      r.memberCount(),
                      r.leader(),
                      p.weekCompletedCount(),
                      p.seasonPoints(),
                      p.rank());
                })
            .toList();
    return new MyGroupsResponse(
        parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        items,
        groups.findPendingRequests(userId).stream()
            .map(
                r ->
                    new MyGroupsResponse.PendingRequest(
                        r.groupId(),
                        r.groupName(),
                        r.avatarKey() == null
                            ? null
                            : storage.publicUrl(r.avatarKey()).orElse(null),
                        cityNames.getOrDefault(r.cityId(), ""),
                        r.memberCount()))
            .toList(),
        groups.findDissolvedIds(userId));
  }

  @Override
  @Transactional(readOnly = true)
  public List<Long> activeMemberIds(long groupId) {
    return groups.findActiveMemberIds(groupId);
  }

  @Override
  @Transactional(readOnly = true)
  public List<ActiveGroup> activeGroups(long userId) {
    return groups.findActive(userId).stream()
        .map(
            r ->
                new ActiveGroup(
                    r.id(),
                    r.name(),
                    r.avatarKey() == null ? null : storage.publicUrl(r.avatarKey()).orElse(null),
                    r.cityId(),
                    r.memberCount()))
        .toList();
  }

  @Override
  @Transactional
  public boolean hasPendingRequest(long userId, long cityId) {
    expiry.expire(Instant.now(clock));
    return groups.findPendingRequests(userId).stream().anyMatch(r -> r.cityId() == cityId);
  }

  @Override
  @Transactional(readOnly = true)
  public int countActiveGroups(long userId) {
    return groups.countActive(userId);
  }
}
