package vn.gotogether.shared.places;

/**
 * Cấu hình tìm địa điểm theo tên (ADM-04): {@code provider} = {@code goong} (prod) hoặc {@code
 * nominatim} (dev, không cần khóa); trống = tắt, form chỉ còn bấm lên bản đồ. Khóa API lấy từ biến
 * môi trường, không ghi vào code (docs/architecture/external-services.md).
 */
@org.springframework.boot.context.properties.ConfigurationProperties(prefix = "app.places")
public record PlaceSearchProperties(
    String provider, String goongApiKey, String goongBaseUrl, String nominatimBaseUrl) {}
