package vn.gotogether.missions.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.missions.api.MissionScheduleChanged;
import vn.gotogether.missions.dto.request.SaveScheduleRequest;
import vn.gotogether.missions.dto.request.SaveScheduleRequest.ScheduleChange;
import vn.gotogether.missions.dto.response.ScheduleCandidateResponse;
import vn.gotogether.missions.dto.response.ScheduleGridResponse;
import vn.gotogether.missions.dto.response.ScheduleGridResponse.Mission;
import vn.gotogether.missions.dto.response.ScheduleGridResponse.Slot;
import vn.gotogether.missions.dto.response.ScheduleGridResponse.Week;
import vn.gotogether.missions.dto.response.ScheduleSeasonResponse;
import vn.gotogether.missions.repository.MissionScheduleRepository;
import vn.gotogether.missions.repository.MissionScheduleRepository.MissionRow;
import vn.gotogether.missions.repository.MissionScheduleRepository.SlotRow;
import vn.gotogether.missions.repository.MissionScheduleRepository.WeekRow;
import vn.gotogether.missions.service.MissionLibraryService.Actor;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-05 Lịch nhiệm vụ: xem lưới, xếp / gỡ / đổi nhiệm vụ rồi lưu. */
@Service
@RequiredArgsConstructor
@Transactional
public class MissionScheduleService {

  static final String ACTION_UPDATE = "MISSION_SCHEDULE_UPDATE";
  static final String TARGET_TYPE = "MISSION_SCHEDULE";

  /** Ba chỗ thường theo thứ tự hiển thị (BR-01); chỗ SECRET khóa ở MVP (BR-07, QĐ-65). */
  private static final List<String> REGULAR_SLOTS = List.of("EASY", "MEDIUM", "HARD");

  /** E2: cảnh báo chỗ trống từ 12:00 Thứ Sáu tuần trước, tức 60 giờ trước 00:00 ngày đầu tuần. */
  private static final Duration WARNING_LEAD = Duration.ofHours(60);

  private final MissionScheduleRepository schedule;
  private final CityApi cities;
  private final SystemParameterApi params;
  private final AdminAuditLogger audit;
  private final ApplicationEventPublisher events;
  private final Clock clock;

  @Transactional(readOnly = true)
  public List<ScheduleSeasonResponse> seasons() {
    return schedule.seasons(Instant.now(clock));
  }

  /** Luồng chính bước 1. */
  @Transactional(readOnly = true)
  public ScheduleGridResponse grid(long seasonId, long cityId) {
    requireSeasonAndCity(seasonId, cityId);
    return buildGrid(seasonId, cityId, Instant.now(clock));
  }

  /** Luồng chính bước 2. */
  @Transactional(readOnly = true)
  public List<ScheduleCandidateResponse> candidates(
      long seasonId, long cityId, String keyword, String difficulty) {
    requireSeasonAndCity(seasonId, cityId);
    return schedule.candidates(seasonId, cityId, keyword, difficulty).stream()
        .map(
            c ->
                new ScheduleCandidateResponse(
                    c.id(),
                    c.code(),
                    c.title(),
                    c.address(),
                    c.difficulty(),
                    points(c.difficulty()),
                    c.scheduledWeekNo()))
        .toList();
  }

  /**
   * AC-01 tới AC-03: kiểm tra mọi ô đã đổi rồi lưu cùng lúc; một ô sai thì không lưu ô nào. BR-06:
   * mỗi ô đổi ghi một dòng nhật ký quản trị (cũ → mới).
   */
  public ScheduleGridResponse save(SaveScheduleRequest req, Actor actor) {
    long seasonId = req.seasonId();
    long cityId = req.cityId();
    CitySummary city = requireSeasonAndCity(seasonId, cityId);
    Instant now = Instant.now(clock);
    schedule.lockSchedule();

    Map<Long, WeekRow> weeks = new HashMap<>();
    schedule.weeks(seasonId).forEach(w -> weeks.put(w.id(), w));
    Map<String, SlotRow> current = new HashMap<>();
    schedule.slots(seasonId, cityId).forEach(s -> current.put(key(s.weekId(), s.slot()), s));

    // Các ô đổi thật sự; ô trùng giá trị hiện tại bỏ qua
    Map<String, ScheduleChange> changes = new LinkedHashMap<>();
    Map<Long, MissionRow> missions = new HashMap<>();
    for (ScheduleChange change : req.changes()) {
      WeekRow week = weeks.get(change.weekId());
      if (week == null || !isSlot(change.slot())) {
        throw new ApiException(ErrorCode.BAD_REQUEST, "Ô lịch không thuộc mùa đã chọn");
      }
      String key = key(week.id(), change.slot());
      if (changes.put(key, change) != null) {
        throw new ApiException(ErrorCode.BAD_REQUEST, "Một ô chỉ đổi một lần trong một lần lưu");
      }
    }
    changes.values().removeIf(c -> sameMission(current.get(key(c.weekId(), c.slot())), c));

    boolean draft = schedule.isDraft(seasonId);
    for (ScheduleChange change : changes.values()) {
      WeekRow week = weeks.get(change.weekId());
      // V-02, BR-07: chỗ Bí mật khóa
      if ("SECRET".equals(change.slot())) {
        throw new BusinessException(MsgCode.MSG_A05_07, HttpStatus.CONFLICT);
      }
      // V-05, BR-03: tuần đã qua thì chỉ xem; tuần đang phát hành chỉ xếp thêm vào ô trống
      if (!draft
          && released(week, now)
          && (ended(week, now) || current.containsKey(key(week.id(), change.slot())))) {
        throw new BusinessException(MsgCode.MSG_A05_04, HttpStatus.CONFLICT);
      }
      if (change.missionId() != null) {
        MissionRow mission =
            missions.computeIfAbsent(change.missionId(), id -> schedule.mission(id).orElse(null));
        // V-01: đúng độ khó, đúng thành phố, Sẵn sàng
        if (mission == null
            || mission.cityId() != cityId
            || !"READY".equals(mission.status())
            || !mission.difficulty().equals(change.slot())) {
          throw new BusinessException(MsgCode.MSG_A05_01, HttpStatus.CONFLICT);
        }
      }
    }

    // V-04, BR-04: nhiệm vụ đã xếp ở mùa khác thì không dùng lại
    List<Long> added =
        changes.values().stream().map(ScheduleChange::missionId).filter(Objects::nonNull).toList();
    if (!schedule.missionsInOtherSeasons(seasonId, added).isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A05_02, HttpStatus.CONFLICT);
    }
    checkNoDuplicate(current, changes, weeks);

    // Gỡ trước, xếp sau để đổi chỗ / hoán đổi không vướng ràng buộc duy nhất (BR-04)
    changes
        .values()
        .forEach(
            c -> {
              if (current.containsKey(key(c.weekId(), c.slot()))) {
                schedule.deleteSlot(c.weekId(), cityId, c.slot());
              }
            });
    for (ScheduleChange c : changes.values()) {
      if (c.missionId() != null) {
        schedule.insertSlot(
            seasonId, c.weekId(), cityId, c.slot(), c.missionId(), actor.accountId(), now);
      }
    }
    for (ScheduleChange c : changes.values()) {
      SlotRow before = current.get(key(c.weekId(), c.slot()));
      MissionRow after = c.missionId() == null ? null : missions.get(c.missionId());
      audit.logChange(
          actor.accountId(),
          actor.role(),
          actor.ipAddress(),
          ACTION_UPDATE,
          TARGET_TYPE,
          String.valueOf(c.weekId()),
          before == null ? null : before.code() + " – " + before.title(),
          after == null ? null : after.code() + " – " + after.title(),
          "Tuần " + weeks.get(c.weekId()).weekNo() + ", " + city.name() + ", " + c.slot());
    }
    // QĐ-58: đề xuất gốc của các nhiệm vụ vừa xếp hoặc gỡ đổi trạng thái theo
    Set<Long> touched = new HashSet<>(added);
    changes.keySet().stream()
        .map(current::get)
        .filter(Objects::nonNull)
        .forEach(s -> touched.add(s.missionId()));
    if (!touched.isEmpty()) {
      events.publishEvent(new MissionScheduleChanged(touched));
    }
    return buildGrid(seasonId, cityId, now);
  }

  // ---------------------------------------------------------------- nội bộ

  /** V-04, BR-04: sau khi áp dụng, một nhiệm vụ chỉ nằm ở một ô trong mùa này. */
  private void checkNoDuplicate(
      Map<String, SlotRow> current, Map<String, ScheduleChange> changes, Map<Long, WeekRow> weeks) {
    Map<Long, Integer> placed = new HashMap<>();
    Set<String> changed = new HashSet<>(changes.keySet());
    current.forEach(
        (k, s) -> {
          if (!changed.contains(k)) {
            placed.put(s.missionId(), weeks.get(s.weekId()).weekNo());
          }
        });
    for (ScheduleChange c : changes.values()) {
      if (c.missionId() == null) {
        continue;
      }
      Integer other = placed.putIfAbsent(c.missionId(), weeks.get(c.weekId()).weekNo());
      if (other != null) {
        throw new BusinessException(MsgCode.MSG_A05_03, HttpStatus.CONFLICT)
            .param("x", Math.min(other, weeks.get(c.weekId()).weekNo()));
      }
    }
  }

  private CitySummary requireSeasonAndCity(long seasonId, long cityId) {
    if (!schedule.seasonExists(seasonId, cityId)) {
      throw new NotFoundException("Thành phố này không có mùa " + seasonId);
    }
    return cities
        .find(cityId)
        .orElseThrow(() -> new ApiException(ErrorCode.BAD_REQUEST, "Thành phố không tồn tại"));
  }

  private ScheduleGridResponse buildGrid(long seasonId, long cityId, Instant now) {
    Map<String, SlotRow> placed = new HashMap<>();
    schedule.slots(seasonId, cityId).forEach(s -> placed.put(key(s.weekId(), s.slot()), s));
    boolean draft = schedule.isDraft(seasonId);
    List<Week> weeks =
        schedule.weeks(seasonId).stream()
            .map(
                w -> {
                  boolean released = !draft && released(w, now);
                  boolean locked = released && ended(w, now); // BR-03
                  boolean addOnly = released && !locked;
                  // E2: ô trống của tuần sắp hoặc đang phát hành
                  boolean nearRelease =
                      !draft && !locked && !now.isBefore(w.startAt().minus(WARNING_LEAD));
                  List<Slot> slots =
                      REGULAR_SLOTS.stream()
                          .map(
                              slot -> {
                                SlotRow row = placed.get(key(w.id(), slot));
                                Mission mission =
                                    row == null
                                        ? null
                                        : new Mission(
                                            row.missionId(),
                                            row.code(),
                                            row.title(),
                                            row.difficulty(),
                                            points(row.difficulty()));
                                return new Slot(slot, mission, mission == null && nearRelease);
                              })
                          .toList();
                  return new Week(
                      w.id(), w.weekNo(), w.startAt(), w.endAt(), locked, addOnly, slots);
                })
            .toList();
    return new ScheduleGridResponse(seasonId, cityId, weeks);
  }

  private static boolean released(WeekRow week, Instant now) {
    return !week.startAt().isAfter(now);
  }

  private static boolean ended(WeekRow week, Instant now) {
    return now.isAfter(week.endAt().plusSeconds(1));
  }

  private int points(String difficulty) {
    return params.getInt(
        switch (difficulty) {
          case "EASY" -> ParamKey.MISSION_POINTS_EASY;
          case "MEDIUM" -> ParamKey.MISSION_POINTS_MEDIUM;
          default -> ParamKey.MISSION_POINTS_HARD;
        });
  }

  private static boolean sameMission(SlotRow row, ScheduleChange change) {
    return row == null
        ? change.missionId() == null
        : change.missionId() != null && row.missionId() == change.missionId();
  }

  private static boolean isSlot(String slot) {
    return REGULAR_SLOTS.contains(slot) || "SECRET".equals(slot);
  }

  private static String key(long weekId, String slot) {
    return weekId + ":" + slot;
  }
}
