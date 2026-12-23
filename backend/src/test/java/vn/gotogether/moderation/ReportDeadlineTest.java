package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import org.junit.jupiter.api.Test;
import vn.gotogether.moderation.domain.ReportCategory;
import vn.gotogether.moderation.domain.ReportDeadline;

/** Hạn xử lý báo cáo (ADM-15 BR-04). */
class ReportDeadlineTest {

  @Test
  void BR04_ADM15_suCoAnToan_hanLa24Gio() {
    assertThat(ReportDeadline.of(ReportCategory.SAFETY, Instant.parse("2026-12-25T03:00:00Z")))
        .isEqualTo("2026-12-26T03:00:00Z");
  }

  @Test
  void BR04_ADM15_danhMucKhac_hanLa3NgayLamViecBoQuaCuoiTuan() {
    // Thứ Sáu 25/12/2026 → Thứ Tư 30/12/2026
    assertThat(ReportDeadline.of(ReportCategory.OTHER, Instant.parse("2026-12-25T03:00:00Z")))
        .isEqualTo("2026-12-30T03:00:00Z");
  }

  @Test
  void BR04_ADM15_tinhNgayTheoGioVietNam() {
    // 18:00 UTC Chủ nhật đã là Thứ Hai ở Việt Nam → Thứ Năm giờ Việt Nam
    assertThat(ReportDeadline.of(ReportCategory.APP_BUG, Instant.parse("2026-12-27T18:00:00Z")))
        .isEqualTo("2026-12-30T18:00:00Z");
  }

  @Test
  void BR04_ADM15_yeuCauGoAnh_hanLa7NgayLamViec() {
    // Thứ Sáu 25/12/2026 → Thứ Ba 05/01/2027
    assertThat(ReportDeadline.ofPhotoRemoval(Instant.parse("2026-12-25T03:00:00Z")))
        .isEqualTo("2027-01-05T03:00:00Z");
  }
}
