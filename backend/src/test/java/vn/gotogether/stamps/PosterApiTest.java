package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.stamps.api.PosterApi;
import vn.gotogether.stamps.repository.PosterRepository;

/** APP-25 BR-02: thông báo đẩy MSG-25-02 khi mùa được chốt. */
class PosterApiTest {

  PosterRepository repository = mock(PosterRepository.class);
  NotificationApi notifications = mock(NotificationApi.class);
  CityApi cities = mock(CityApi.class);
  SystemParameterApi params = mock(SystemParameterApi.class);
  PosterApi api = new PosterApi(repository, notifications, cities, params);

  @Test
  void AT_04_APP25_everyUserWithAPosterGetsMsg2502() {
    when(params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS)).thenReturn(2);
    when(cities.list()).thenReturn(List.of(new CitySummary(2, "DN", "Đà Nẵng", "ĐN")));
    when(repository.usersWithMinStamps(5L, 2)).thenReturn(List.of(1L, 2L));

    int n = api.notifyPosterReady(5L, 2L, "Mùa 3");

    assertThat(n).isEqualTo(2);
    ArgumentCaptor<Message> message = ArgumentCaptor.forClass(Message.class);
    verify(notifications).send(eq(1L), any(), message.capture(), eq("/cities/2/poster?season=5"));
    assertThat(message.getValue().type()).isEqualTo("MSG-25-02");
    assertThat(message.getValue().params()).isEqualTo(Map.of("x", "3", "thành phố", "Đà Nẵng"));
    verify(notifications).send(eq(2L), any(), any(), any());
  }

  @Test
  void usersUnderTheThresholdAreNotNotified() {
    when(params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS)).thenReturn(2);
    when(cities.list()).thenReturn(List.of());
    when(repository.usersWithMinStamps(5L, 2)).thenReturn(List.of());

    api.notifyPosterReady(5L, 2L, "Mùa 3");

    verify(notifications, never())
        .send(org.mockito.ArgumentMatchers.anyLong(), any(), any(), any());
  }
}
