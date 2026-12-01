package vn.gotogether.settings.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.settings.api.ParamValueType;

/**
 * Tham số hệ thống chỉnh ở ADM-22 (QĐ-47). Không kế thừa {@code BaseEntity}: khóa là {@code
 * param_key}, bảng không có cột xóa mềm (xem database-v1.md).
 */
@Getter
@Setter
@Entity
@Table(name = "system_parameter")
public class SystemParameter {

  @Id
  @Column(name = "param_key", length = 100)
  private String paramKey;

  @Column(name = "param_value", nullable = false, length = 2000)
  private String paramValue;

  @Enumerated(EnumType.STRING)
  @Column(name = "value_type", nullable = false, length = 20)
  private ParamValueType valueType;

  @Column(name = "group_code", nullable = false, length = 30)
  private String groupCode;

  @Column(name = "description", nullable = false, length = 300)
  private String description;

  @Column(name = "min_value")
  private Integer minValue;

  @Column(name = "max_value")
  private Integer maxValue;

  @Column(name = "updated_at")
  private Instant updatedAt;

  @Column(name = "updated_by", length = 100)
  private String updatedBy;
}
