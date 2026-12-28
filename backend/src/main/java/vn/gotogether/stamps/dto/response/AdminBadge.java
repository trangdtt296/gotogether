package vn.gotogether.stamps.dto.response;

import vn.gotogether.missions.api.StampIconApi.StampIconOption;

/**
 * Một huy hiệu ở ADM-20.
 *
 * @param builtIn huy hiệu có sẵn cùng hệ thống, được phép không chọn hình (BR-09)
 * @param stampIcon hình đã chọn; {@code null} thì app dùng biểu tượng có sẵn theo {@code code}
 * @param thresholdEditable {@code false} với huy hiệu tính theo số tuần thật của mùa (QĐ-74)
 * @param awardedCount số người đã nhận, không thu hồi (BR-04)
 */
public record AdminBadge(
    long id,
    String code,
    boolean builtIn,
    String name,
    String description,
    String ruleType,
    int threshold,
    boolean thresholdEditable,
    boolean enabled,
    int awardedCount,
    StampIconOption stampIcon) {}
