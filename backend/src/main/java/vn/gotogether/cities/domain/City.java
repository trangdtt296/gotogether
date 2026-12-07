package vn.gotogether.cities.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import vn.gotogether.shared.persistence.BaseEntity;

/** Thành phố (bảng {@code city}, ADM-18). */
@Getter
@Setter
@Entity
@Table(name = "city")
public class City extends BaseEntity {

  @Column(name = "code", nullable = false, length = 10, updatable = false)
  private String code;

  @Column(name = "name", nullable = false, length = 100)
  private String name;

  @Column(name = "short_name", nullable = false, length = 20)
  private String shortName;

  @Column(name = "sort_order", nullable = false)
  private int sortOrder;

  @Enumerated(EnumType.STRING)
  @Column(name = "status", nullable = false, length = 20)
  private CityStatus status;

  /**
   * Vùng địa lý dạng GeoJSON {@code MultiPolygon} (kinh độ, vĩ độ – WGS84), dùng cho APP-08 BR-03
   * và APP-17 BR-02. Null khi chưa vẽ vùng.
   */
  @JdbcTypeCode(SqlTypes.JSON)
  @Column(name = "boundary_geojson", columnDefinition = "jsonb")
  private String boundaryGeojson;
}
