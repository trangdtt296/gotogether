package vn.gotogether.notifications.service.push;

import com.google.auth.oauth2.ServiceAccountCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.ApnsConfig;
import com.google.firebase.messaging.Aps;
import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.Notification;
import com.google.firebase.messaging.SendResponse;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Base64;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.DisposableBean;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import vn.gotogether.shared.config.AppProperties;

/**
 * Gửi push qua Firebase Cloud Messaging (prod, KAN-16), gửi thẳng tới Firebase Installation ID
 * (FID) app báo lên (firebase_messaging {@code onRegistered}); API token FCM kiểu cũ đã bị đánh dấu
 * deprecated. Khóa service account lấy từ biến môi trường {@code FIREBASE_CREDENTIALS_JSON} (JSON
 * hoặc base64) hoặc file ở {@code FIREBASE_CREDENTIALS_PATH}; không commit.
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.push.mode", havingValue = "fcm")
public class FcmPushSender implements PushSender, DisposableBean {

  /** FCM nhận tối đa 500 tin mỗi lần gửi. */
  private static final int MAX_TOKENS_PER_CALL = 500;

  /** Lỗi cho biết FID không còn dùng được, cần xóa khỏi user_device. */
  private static final Set<MessagingErrorCode> INVALID_TOKEN_ERRORS =
      EnumSet.of(
          MessagingErrorCode.UNREGISTERED,
          MessagingErrorCode.INVALID_ARGUMENT,
          MessagingErrorCode.SENDER_ID_MISMATCH);

  private final FirebaseApp app;
  private final FirebaseMessaging messaging;

  public FcmPushSender(AppProperties props) {
    try (InputStream in = openCredentials(props.push())) {
      ServiceAccountCredentials credentials = ServiceAccountCredentials.fromStream(in);
      FirebaseOptions options =
          FirebaseOptions.builder()
              .setCredentials(credentials)
              .setProjectId(credentials.getProjectId())
              .build();
      this.app = FirebaseApp.initializeApp(options, "gotogether-push");
    } catch (IOException e) {
      throw new UncheckedIOException("Không đọc được khóa Firebase", e);
    }
    this.messaging = FirebaseMessaging.getInstance(app);
    log.info("Push FCM: project={}", app.getOptions().getProjectId());
  }

  /**
   * Khóa lấy từ {@code app.push.credentials-json} (JSON thô hoặc base64) nếu có, không thì từ file
   * ở {@code app.push.credentials-path}. Không ghi nội dung khóa vào log.
   */
  private static InputStream openCredentials(AppProperties.Push push) throws IOException {
    if (push != null && StringUtils.hasText(push.credentialsJson())) {
      String value = push.credentialsJson().strip();
      byte[] json;
      if (value.startsWith("{")) {
        json = value.getBytes(StandardCharsets.UTF_8);
      } else {
        try {
          json = Base64.getMimeDecoder().decode(value);
        } catch (IllegalArgumentException e) {
          throw new IllegalStateException(
              "app.push.credentials-json (FIREBASE_CREDENTIALS_JSON) phải là JSON hoặc base64 của JSON");
        }
      }
      return new ByteArrayInputStream(json);
    }
    if (push != null && StringUtils.hasText(push.credentialsPath())) {
      return Files.newInputStream(Path.of(push.credentialsPath()));
    }
    throw new IllegalStateException(
        "Thiếu khóa Firebase: đặt FIREBASE_CREDENTIALS_JSON hoặc FIREBASE_CREDENTIALS_PATH");
  }

  @Override
  public PushResult send(PushMessage message) {
    List<String> tokens = message.tokens();
    int success = 0;
    List<String> invalid = new ArrayList<>();
    for (int from = 0; from < tokens.size(); from += MAX_TOKENS_PER_CALL) {
      List<String> batch =
          tokens.subList(from, Math.min(from + MAX_TOKENS_PER_CALL, tokens.size()));
      BatchResponse response;
      try {
        response = messaging.sendEach(toMessages(message, batch));
      } catch (FirebaseMessagingException e) {
        log.warn("Gửi push thất bại: {}", e.getMessagingErrorCode(), e);
        continue;
      }
      success += response.getSuccessCount();
      List<SendResponse> results = response.getResponses();
      for (int i = 0; i < results.size(); i++) {
        FirebaseMessagingException error = results.get(i).getException();
        if (error != null && INVALID_TOKEN_ERRORS.contains(error.getMessagingErrorCode())) {
          invalid.add(batch.get(i));
        }
      }
    }
    return new PushResult(success, invalid);
  }

  private static List<Message> toMessages(PushMessage message, List<String> tokens) {
    Notification notification =
        Notification.builder().setTitle(message.title()).setBody(message.body()).build();
    AndroidConfig android =
        AndroidConfig.builder().setPriority(AndroidConfig.Priority.HIGH).build();
    ApnsConfig apns =
        ApnsConfig.builder().setAps(Aps.builder().setSound("default").build()).build();
    return tokens.stream()
        .map(
            token ->
                Message.builder()
                    .setFid(token)
                    .setNotification(notification)
                    .putAllData(message.data())
                    .setAndroidConfig(android)
                    .setApnsConfig(apns)
                    .build())
        .toList();
  }

  @Override
  public void destroy() {
    app.delete();
  }
}
