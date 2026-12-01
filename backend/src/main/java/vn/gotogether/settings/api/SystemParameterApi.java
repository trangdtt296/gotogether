package vn.gotogether.settings.api;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.domain.ParamValueType;
import vn.gotogether.settings.domain.SystemParameter;
import vn.gotogether.settings.repository.SystemParameterRepository;

/**
 * Đọc tham số vận hành (giới hạn, thời gian, bán kính, điểm) từ bảng {@code system_parameter}
 * (ADM-22, QĐ-47). Code nghiệp vụ không ghi cứng các con số này.
 *
 * <p>Đọc thẳng database mỗi lần gọi để giá trị admin vừa sửa có hiệu lực ngay. Khóa không tồn tại
 * là lỗi cấu hình (thiếu seed), không phải lỗi người dùng.
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SystemParameterApi {

  private final SystemParameterRepository repository;

  public int getInt(String key) {
    return Integer.parseInt(find(key, ParamValueType.INT).getParamValue().strip());
  }

  public boolean getBoolean(String key) {
    return Boolean.parseBoolean(find(key, ParamValueType.BOOLEAN).getParamValue().strip());
  }

  public String getString(String key) {
    return find(key, ParamValueType.STRING).getParamValue();
  }

  private SystemParameter find(String key, ParamValueType expected) {
    SystemParameter p =
        repository
            .findById(key)
            .orElseThrow(() -> new IllegalStateException("Thiếu tham số hệ thống: " + key));
    if (p.getValueType() != expected) {
      throw new IllegalStateException(
          "Tham số " + key + " có kiểu " + p.getValueType() + ", không phải " + expected);
    }
    return p;
  }
}
