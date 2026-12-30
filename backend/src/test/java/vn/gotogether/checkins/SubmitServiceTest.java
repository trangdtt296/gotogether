package vn.gotogether.checkins;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import vn.gotogether.checkins.dto.response.SubmitResponse;
import vn.gotogether.checkins.repository.CheckinRepository;
import vn.gotogether.checkins.repository.CheckinRepository.AttemptRow;
import vn.gotogether.checkins.service.SubmitService;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.api.StampApi;

/** APP-19: kiểm tra phía máy chủ khi gửi ảnh kép (V-01..V-05, V-07, BR-02, BR-05). */
class SubmitServiceTest {

  static final Instant CHECKIN = Instant.parse("2026-12-14T10:00:00Z");

  CheckinRepository repository = mock(CheckinRepository.class);
  GroupApi groups = mock(GroupApi.class);
  SystemParameterApi parameters = mock(SystemParameterApi.class);
  FileStorage storage = mock(FileStorage.class);
  StampApi stamps = mock(StampApi.class);
  Instant now = CHECKIN.plusSeconds(60);
  int minFaces = 2;
  SubmitService service;

  final MockMultipartFile photo =
      new MockMultipartFile(
          "photo",
          "a.jpg",
          "image/jpeg",
          new byte[] {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 0, 0, 0, 0, 0, 0, 0});

  @BeforeEach
  void setUp() {
    Clock clock =
        new Clock() {
          @Override
          public java.time.ZoneId getZone() {
            return ZoneOffset.UTC;
          }

          @Override
          public Clock withZone(java.time.ZoneId zone) {
            return this;
          }

          @Override
          public Instant instant() {
            return now;
          }
        };
    service =
        new SubmitService(
            repository,
            groups,
            parameters,
            storage,
            clock,
            stamps,
            mock(vn.gotogether.notifications.api.NotificationApi.class));
    when(parameters.getInt(ParamKey.MISSION_UPLOAD_GRACE_SECONDS)).thenReturn(10);
    when(parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION)).thenReturn(2);
    when(parameters.getInt(ParamKey.MISSION_POINTS_EASY)).thenReturn(1);
    when(groups.activeGroups(1L)).thenReturn(List.of(new ActiveGroup(7, "Nhóm", null, 3, 3)));
    when(groups.activeMemberIds(7L)).thenReturn(List.of(1L, 2L, 4L));
    when(repository.missionTitle(5L)).thenReturn("Nhiệm vụ");
    when(repository.missionTitle(10L)).thenReturn("Nhiệm vụ");
    attempt("CHECKED_IN", CHECKIN.plusSeconds(120), CHECKIN.plusSeconds(86_400));
    when(repository.insertCompletion(any(), any(), anyInt(), anyString(), anyInt()))
        .thenReturn(Optional.of(50L));
  }

  void attempt(String status, Instant submitDeadline, Instant weekEnd) {
    when(repository.lockAttempt(9L))
        .thenReturn(
            Optional.of(
                new AttemptRow(
                    9, 5, 10, 7, 1, status, submitDeadline, "EASY", 3, 2, 4, weekEnd, minFaces)));
  }

  MsgCode rejected(long userId) {
    return rejectedWith(userId).getMsgCode();
  }

  BusinessException rejectedWith(long userId) {
    return org.junit.jupiter.api.Assertions.assertThrows(
        BusinessException.class, () -> service.submit(userId, 9L, photo, 2));
  }

  @Test
  void validSubmitRecordsCompletionForCurrentMembers() {
    SubmitResponse r = service.submit(1L, 9L, photo, 2);
    assertThat(r.completionId()).isEqualTo(50L);
    assertThat(r.points()).isEqualTo(1);
    assertThat(r.memberCount()).isEqualTo(3);
    verify(repository).insertParticipants(50L, List.of(1L, 2L, 4L));
    verify(repository).finishAttempt(eq(9L), eq("COMPLETED"), any());
    // APP-22 BR-06: tem cho mọi thành viên lúc ghi nhận
    org.mockito.ArgumentCaptor<StampApi.Award> award =
        org.mockito.ArgumentCaptor.forClass(StampApi.Award.class);
    verify(stamps).award(award.capture());
    assertThat(award.getValue().userIds()).containsExactly(1L, 2L, 4L);
  }

  @Test
  void AT_13_APP47_submitDuringMaintenanceIsRejectedAndAttemptUntouched() {
    when(parameters.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)).thenReturn(true);
    assertThat(rejected(1L)).isEqualTo(MsgCode.MSG_47_02);
    // Lượt không bị khóa, không ghi nhận, không đổi trạng thái (không tính lỗi)
    org.mockito.Mockito.verify(repository, org.mockito.Mockito.never()).lockAttempt(anyLong());
    org.mockito.Mockito.verify(repository, org.mockito.Mockito.never())
        .finishAttempt(anyLong(), any(), any());
  }

  @Test
  void AT_02_APP19_uploadStartingWithinGraceIsAccepted() {
    now = CHECKIN.plusSeconds(120 + 9); // đã quá 2 phút nhưng còn trong 10 giây gia hạn
    assertThat(service.submit(1L, 9L, photo, 2).completionId()).isEqualTo(50L);
  }

  @Test
  void AT_03_APP19_uploadAfterGraceIsRejectedWithMsg2104() {
    now = CHECKIN.plusSeconds(120 + 15);
    assertThat(rejected(1L)).isEqualTo(MsgCode.MSG_21_04);
  }

  @Test
  void AT_04_APP19_participantsAreTheMembersAtRecordingTime() {
    // C đã rời, D vừa vào: danh sách lấy đúng lúc ghi nhận
    when(groups.activeMemberIds(7L)).thenReturn(List.of(1L, 2L, 5L, 6L));
    service.submit(1L, 9L, photo, 2);
    verify(repository).insertParticipants(50L, List.of(1L, 2L, 5L, 6L));
  }

  @Test
  void AT_06_APP19_senderNoLongerInGroupIsRejectedWithMsg2107() {
    when(groups.activeGroups(1L)).thenReturn(List.of());
    assertThat(rejected(1L)).isEqualTo(MsgCode.MSG_21_07);
  }

  @Test
  void AT_01_APP19_secondSubmitOfSameGroupIsRejectedWithMsg2106() {
    when(repository.insertCompletion(any(), any(), anyInt(), anyString(), anyInt()))
        .thenReturn(Optional.empty());
    // lần đọc đầu (trước khi ghi) chưa có ai, lần sau có người vào trước
    when(repository.completion(5, 7))
        .thenReturn(
            Optional.empty(),
            Optional.of(
                new CheckinRepository.CompletionInfo(
                    "Hoàng Nam", Instant.parse("2026-12-15T02:30:00Z"))));
    BusinessException e = rejectedWith(1L);
    assertThat(e.getMsgCode()).isEqualTo(MsgCode.MSG_21_06);
    // gửi cùng lúc cũng báo đúng người vào trước và giờ
    assertThat(e.getParams()).containsEntry("Tên", "Hoàng Nam").containsEntry("giờ", "02:30");
    verify(storage).delete(anyString());
  }

  @Test
  void V03_APP19_alreadyCompletedGroupIsRejectedWithMsg2106() {
    when(repository.completion(5, 7))
        .thenReturn(
            Optional.of(
                new CheckinRepository.CompletionInfo(
                    "Hoàng Nam", Instant.parse("2026-12-15T02:30:00Z"))));
    BusinessException e = rejectedWith(1L);
    assertThat(e.getMsgCode()).isEqualTo(MsgCode.MSG_21_06);
    // APP-21 A5: {Tên} người gửi trước, {giờ} theo múi giờ của đồng hồ máy chủ
    assertThat(e.getParams()).containsEntry("Tên", "Hoàng Nam").containsEntry("giờ", "02:30");
  }

  @Test
  void V02_APP19_closedWeekIsRejectedWithMsg2105() {
    attempt("CHECKED_IN", CHECKIN.plusSeconds(120), CHECKIN.minusSeconds(60));
    assertThat(rejected(1L)).isEqualTo(MsgCode.MSG_21_05);
  }

  @Test
  void V04_APP19_groupUnderTwoMembersIsRejectedWithMsg2110() {
    when(groups.activeGroups(1L)).thenReturn(List.of(new ActiveGroup(7, "Nhóm", null, 3, 1)));
    assertThat(rejected(1L)).isEqualTo(MsgCode.MSG_21_10);
  }

  @Test
  void V05_APP19_underTwoFacesIsRejectedWithMsg1804() {
    MsgCode code =
        org.junit.jupiter.api.Assertions.assertThrows(
                BusinessException.class, () -> service.submit(1L, 9L, photo, 1))
            .getMsgCode();
    assertThat(code).isEqualTo(MsgCode.MSG_18_04);
  }

  @Test
  void V05_APP19_minFacesOfTheAttemptIsUsed() {
    minFaces = 3;
    attempt("CHECKED_IN", CHECKIN.plusSeconds(120), CHECKIN.plusSeconds(86_400));
    BusinessException error = rejectedWith(1L);
    assertThat(error.getMsgCode()).isEqualTo(MsgCode.MSG_18_04);
    assertThat(error.getParams()).containsEntry("số", 3);
  }

  @Test
  void V07_APP19_onlyTheCheckinUserMaySubmit() {
    assertThat(rejected(2L)).isEqualTo(MsgCode.MSG_21_07);
  }
}
