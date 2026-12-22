package vn.gotogether.shared.analytics;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;

/** KAN-20: sự kiện máy chủ ghi một dòng {@code event=<tên> khóa=giá trị} qua logger analytics. */
@ExtendWith(OutputCaptureExtension.class)
class ServerEventsTest {

  @Test
  void recordsEventNameAndPropertiesInOrder(CapturedOutput output) {
    ServerEvents.record("schedule_save", "changes", 3, "draft", true);

    assertThat(output).contains("analytics").contains("event=schedule_save changes=3 draft=true");
  }

  @Test
  void eventWithoutProperties(CapturedOutput output) {
    ServerEvents.record("dashboard_view");

    assertThat(output).contains("event=dashboard_view");
  }

  @Test
  void oddKeyValuesAreRejected() {
    assertThatThrownBy(() -> ServerEvents.record("x", "only-key"))
        .isInstanceOf(IllegalArgumentException.class);
  }
}
