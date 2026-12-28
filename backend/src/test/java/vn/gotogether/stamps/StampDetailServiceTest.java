package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.repository.StampRepository.DetailRow;
import vn.gotogether.stamps.service.StampDetailService;

class StampDetailServiceTest {

  private final StampRepository repository = mock(StampRepository.class);
  private final GroupApi groups = mock(GroupApi.class);
  private final StampDetailService service =
      new StampDetailService(repository, groups, mock(FileStorage.class));

  @Test
  @DisplayName("V-01 (APP-23): tem không thuộc hộ chiếu thì trả MSG-23-02")
  void notOwned() {
    when(repository.detail(1, 9)).thenReturn(Optional.empty());

    assertThatThrownBy(() -> service.detail(1, 9))
        .isInstanceOfSatisfying(
            BusinessException.class, e -> assertThat(e.getMsgCode()).isEqualTo(MsgCode.MSG_23_02));
  }

  @Test
  @DisplayName("BR-01 (APP-23): đã rời nhóm vẫn xem được tem, kèm tem trước và sau")
  void leftGroup() {
    when(repository.detail(1, 9))
        .thenReturn(
            Optional.of(
                new DetailRow(
                    9,
                    1,
                    "EASY",
                    1,
                    3,
                    "Cà phê",
                    "Phố cổ",
                    "Hà Nội",
                    Instant.parse("2026-12-10T03:00:00Z"),
                    7,
                    "Đi đâu",
                    "completion-photos/a.jpg",
                    false,
                    null)));
    when(repository.missionIds(1, 1)).thenReturn(List.of(5L, 9L, 11L));
    when(groups.activeGroups(1)).thenReturn(List.of());

    var result = service.detail(1, 9);

    assertThat(result.leftGroup()).isTrue();
    assertThat(result.prevMissionId()).isEqualTo(5L);
    assertThat(result.nextMissionId()).isEqualTo(11L);
  }
}
