package vn.gotogether.cities.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.shared.persistence.BaseEntity;

/** Thành phố (bảng {@code city}, ADM-18). Chưa ánh xạ ranh giới địa lý (APP-08). */
@Getter
@Setter
@Entity
@Table(name = "city")
public class City extends BaseEntity {

  /** Trạng thái thành phố người chơi chọn được. */
  public static final String STATUS_ACTIVE = "ACTIVE";

  @Column(name = "code", nullable = false, length = 10)
  private String code;

  @Column(name = "name", nullable = false, length = 100)
  private String name;

  @Column(name = "short_name", nullable = false, length = 20)
  private String shortName;

  @Column(name = "sort_order", nullable = false)
  private int sortOrder;

  @Column(name = "status", nullable = false, length = 20)
  private String status;
}
