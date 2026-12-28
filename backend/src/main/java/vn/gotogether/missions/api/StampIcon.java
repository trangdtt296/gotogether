package vn.gotogether.missions.api;

/**
 * Hình ở giữa con tem (ADM-20 BR-06).
 *
 * @param key khóa hình có sẵn, app tự vẽ
 * @param imageUrl ảnh PNG một màu do admin tải lên; {@code null} với hình có sẵn
 */
public record StampIcon(String key, String imageUrl) {}
