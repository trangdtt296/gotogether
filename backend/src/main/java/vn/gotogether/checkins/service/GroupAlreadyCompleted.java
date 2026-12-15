package vn.gotogether.checkins.service;

import java.time.Clock;
import java.time.format.DateTimeFormatter;
import org.springframework.http.HttpStatus;
import vn.gotogether.checkins.repository.CheckinRepository.CompletionInfo;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** MSG-21-06 (APP-21 A5): kèm {Tên} người gửi trước và {giờ} (giờ Việt Nam) để màn hình điền. */
final class GroupAlreadyCompleted {

  private static final DateTimeFormatter HOUR = DateTimeFormatter.ofPattern("HH:mm");

  private GroupAlreadyCompleted() {}

  static BusinessException of(CompletionInfo info, Clock clock) {
    return new BusinessException(MsgCode.MSG_21_06, HttpStatus.CONFLICT)
        .param("Tên", info.submitterName())
        .param("giờ", HOUR.format(info.completedAt().atZone(clock.getZone())));
  }
}
