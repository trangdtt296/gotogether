package vn.gotogether.users.api;

import java.time.Instant;

/** Nhận yêu cầu bản sao dữ liệu cá nhân (ADM-24 A2). */
public interface DataExportApi {

  /**
   * Tạo yêu cầu, hoặc giữ yêu cầu đang chờ nếu đã có (BR-08).
   *
   * @return hạn xử lý của yêu cầu đang chờ
   */
  Instant request(long userId);
}
