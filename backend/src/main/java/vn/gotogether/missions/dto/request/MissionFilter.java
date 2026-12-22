package vn.gotogether.missions.dto.request;

/** Bộ lọc bảng Kho nhiệm vụ (ADM-03 luồng chính bước 2); {@code null} là không lọc. */
public record MissionFilter(
    String keyword, Long cityId, String type, String difficulty, String source, String status) {}
