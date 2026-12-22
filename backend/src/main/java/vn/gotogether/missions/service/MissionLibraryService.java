package vn.gotogether.missions.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.missions.dto.request.MissionFilter;
import vn.gotogether.missions.dto.response.AdminMissionResponse;
import vn.gotogether.missions.repository.MissionLibraryRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.web.PageResponse;

/** ADM-03 Kho nhiệm vụ: danh sách, nhân bản sang thành phố bất kỳ, xóa. */
@Service
@RequiredArgsConstructor
@Transactional
public class MissionLibraryService {

  static final String ACTION_CLONE = "MISSION_CLONE";
  static final String ACTION_DELETE = "MISSION_DELETE";
  static final String TARGET_TYPE = "MISSION";

  private static final int PAGE_SIZE_MAX = 100;

  private final MissionLibraryRepository missions;
  private final CityApi cities;
  private final SystemParameterApi params;
  private final AdminAuditLogger audit;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  @Transactional(readOnly = true)
  public PageResponse<AdminMissionResponse> search(
      MissionFilter filter, String sort, int page, int size) {
    int pageNo = Math.max(page, 1);
    int pageSize = Math.clamp(size, 1, PAGE_SIZE_MAX);
    Instant now = Instant.now(clock);
    long total = missions.count(filter, now);
    return new PageResponse<>(
        missions.search(filter, sort, now, pageSize, (long) (pageNo - 1) * pageSize).stream()
            .map(this::withPoints)
            .toList(),
        pageNo,
        pageSize,
        total,
        (int) ((total + pageSize - 1) / pageSize));
  }

  /** A1, AC-02, BR-01, AT-01: bản gốc không đổi. */
  public AdminMissionResponse cloneToCity(long id, long cityId, Actor actor) {
    Instant now = Instant.now(clock);
    AdminMissionResponse source = find(id, now);
    // BR-01: chọn được mọi thành phố, kể cả thành phố hiện tại (quyết định 10/12/2026)
    if (!cities.exists(cityId)) {
      throw new ApiException(ErrorCode.BAD_REQUEST, "Thành phố không tồn tại");
    }
    long cloneId = missions.insertClone(id, cityId, actor.accountId(), now);
    AdminMissionResponse clone = find(cloneId, now);
    log(actor, ACTION_CLONE, cloneId, clone.code() + " nhân bản từ " + source.code());
    return clone;
  }

  /** A2, AC-03: xóa nhiệm vụ chưa từng xếp lịch (V-01, BR-03). */
  public void delete(long id, Actor actor) {
    Instant now = Instant.now(clock);
    missions.lockSchedule();
    AdminMissionResponse mission = find(id, now);
    // E1: đã xếp vào lịch thì không xóa được, tem và lịch sử trỏ vào nhiệm vụ
    missions
        .scheduledWeek(id)
        .ifPresent(
            week -> {
              throw new BusinessException(MsgCode.MSG_A03_02, HttpStatus.CONFLICT).param("x", week);
            });
    missions.delete(id, actor.accountId(), now);
    log(actor, ACTION_DELETE, id, mission.code() + " – " + mission.title());
  }

  private AdminMissionResponse find(long id, Instant now) {
    return missions
        .find(id, now)
        .map(this::withPoints)
        .orElseThrow(() -> new NotFoundException("Không có nhiệm vụ " + id));
  }

  private AdminMissionResponse withPoints(AdminMissionResponse mission) {
    ParamKey key =
        switch (mission.difficulty()) {
          case "EASY" -> ParamKey.MISSION_POINTS_EASY;
          case "MEDIUM" -> ParamKey.MISSION_POINTS_MEDIUM;
          default -> ParamKey.MISSION_POINTS_HARD;
        };
    return mission.withPoints(params.getInt(key));
  }

  private void log(Actor actor, String action, long missionId, String reason) {
    audit.log(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        action,
        TARGET_TYPE,
        String.valueOf(missionId),
        reason);
  }
}
