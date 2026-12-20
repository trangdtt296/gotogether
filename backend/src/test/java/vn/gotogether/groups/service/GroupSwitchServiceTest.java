package vn.gotogether.groups.service;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.time.GameWeekService;

class GroupSwitchServiceTest {

  @Test
  void AT_01_APP14_secondSwitchInSameWeekIsRejected_nextWeekIsAllowed() {
    GroupWriteRepository groups = mock(GroupWriteRepository.class);
    SystemParameterApi parameters = mock(SystemParameterApi.class);
    var service =
        new GroupSwitchService(
            groups, parameters, mock(GameWeekService.class), mock(GroupNotifier.class));
    Instant week = Instant.parse("2026-12-13T17:00:00Z");
    Instant nextWeek = week.plusSeconds(7 * 86_400);
    when(groups.hasJoinedCity(1L, 10L)).thenReturn(true);
    when(parameters.getInt(ParamKey.GROUP_SWITCH_PER_WEEK)).thenReturn(1);
    // đã rời A và vào B trong tuần này
    when(groups.currentSeasonWeekStart(10L, week)).thenReturn(Optional.of(week));
    when(groups.countSwitches(1L, 10L, week)).thenReturn(1);
    when(groups.currentSeasonWeekStart(10L, nextWeek)).thenReturn(Optional.of(nextWeek));
    when(groups.countSwitches(1L, 10L, nextWeek)).thenReturn(0);

    // SRS ghi MSG-14-11 nhưng mã này đang trùng "Nhóm đã đủ người" (docs/ba-notes.md)
    assertThatThrownBy(() -> service.checkLimit(1L, 10L, week)).isInstanceOf(ApiException.class);
    assertThatCode(() -> service.checkLimit(1L, 10L, nextWeek)).doesNotThrowAnyException();
  }
}
