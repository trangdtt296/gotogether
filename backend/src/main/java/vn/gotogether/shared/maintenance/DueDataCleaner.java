package vn.gotogether.shared.maintenance;

/**
 * Một loại dữ liệu đến hạn dọn (ADM-22 BR-06, QĐ-82). Module sở hữu bảng tự cài đặt; không có tác
 * vụ tự chạy theo giờ, chỉ chạy khi admin bấm “Dọn dữ liệu”.
 */
public interface DueDataCleaner {

  DueDataKind kind();

  /** Số bản ghi đến hạn lúc này. */
  long countDue();

  /** Dọn hết phần đến hạn; bấm lại vẫn an toàn. @return số bản ghi đã dọn */
  long cleanDue();
}
