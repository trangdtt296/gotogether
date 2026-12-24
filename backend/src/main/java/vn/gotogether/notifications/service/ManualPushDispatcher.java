package vn.gotogether.notifications.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.notifications.repository.ManualPushRepository;
import vn.gotogether.notifications.repository.ManualPushRepository.Campaign;
import vn.gotogether.notifications.repository.ManualPushRepository.Delivery;
import vn.gotogether.notifications.service.ManualPushService.ManualPushCreated;
import vn.gotogether.notifications.service.push.PushSender;
import vn.gotogether.notifications.service.push.PushSender.PushMessage;
import vn.gotogether.notifications.service.push.PushSender.PushResult;

/** Gửi đẩy một lần gửi thủ công ở nền, từng đoạn người nhận (ADM-21 AC-01). */
@Slf4j
@Component
@RequiredArgsConstructor
class ManualPushDispatcher {

  private static final int CHUNK = 500;

  private final ManualPushRepository repository;
  private final PushSender sender;
  private final JdbcTemplate jdbc;

  @Async
  @TransactionalEventListener
  void onCreated(ManualPushCreated event) {
    dispatch(event.campaignId(), event.route());
  }

  void dispatch(long campaignId, String route) {
    try {
      Campaign campaign = repository.campaign(campaignId);
      long after = 0;
      List<Long> ids;
      while (!(ids = repository.notificationIds(campaignId, after, CHUNK)).isEmpty()) {
        long last = ids.getLast();
        push(campaignId, campaign, route, after, last);
        after = last;
      }
      repository.finish(campaignId, "SENT");
    } catch (RuntimeException e) {
      log.error("Gửi đẩy thủ công bị gián đoạn: campaign={}", campaignId, e);
      repository.finish(campaignId, "FAILED");
    }
  }

  private void push(long campaignId, Campaign campaign, String route, long after, long last) {
    Map<Long, List<String>> tokens = new LinkedHashMap<>();
    for (Delivery d : repository.deliveries(campaignId, campaign.category(), after, last)) {
      tokens.computeIfAbsent(d.notificationId(), id -> new ArrayList<>()).add(d.token());
    }
    if (tokens.isEmpty()) {
      return;
    }
    List<Long> ids = List.copyOf(tokens.keySet());
    List<PushResult> results =
        sender.sendAll(
            ids.stream()
                .map(
                    id ->
                        new PushMessage(
                            tokens.get(id),
                            campaign.title(),
                            campaign.body(),
                            Map.of(
                                "route",
                                route,
                                "id",
                                String.valueOf(id),
                                "type",
                                ManualPushService.TYPE)))
                .toList());
    List<Long> pushed = new ArrayList<>();
    for (int i = 0; i < ids.size(); i++) {
      if (results.get(i).successCount() > 0) {
        pushed.add(ids.get(i));
      }
      for (String token : results.get(i).invalidTokens()) {
        jdbc.update("UPDATE user_device SET push_token = NULL WHERE push_token = ?", token);
      }
    }
    repository.markPushed(campaignId, pushed);
  }
}
