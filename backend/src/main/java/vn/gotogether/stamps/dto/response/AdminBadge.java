package vn.gotogether.stamps.dto.response;

/**
 * Một huy hiệu ở ADM-20.
 *
 * @param thresholdEditable {@code false} với huy hiệu tính theo số tuần thật của mùa (QĐ-74)
 * @param awardedCount số người đã nhận, không thu hồi (BR-04)
 */
public record AdminBadge(
    long id,
    String code,
    String name,
    String description,
    String ruleType,
    int threshold,
    boolean thresholdEditable,
    boolean enabled,
    int awardedCount) {}
