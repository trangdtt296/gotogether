package vn.gotogether.moderation.dto.response;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

/**
 * Hồ sơ người dùng (ADM-16 luồng chính 2).
 *
 * @param loginMethods PASSWORD, GOOGLE, APPLE
 * @param birthDate đủ ngày tháng năm, chỉ trả cho vai trò Quản trị (BR-03)
 * @param purgeAfter ngày xóa vĩnh viễn, chỉ có khi đang chờ xóa
 * @param lockReason lý do lần khóa gần nhất, chỉ có khi đang bị khóa
 */
public record AdminUserDetail(
    long id,
    String code,
    String username,
    String displayName,
    String email,
    String avatarUrl,
    List<String> loginMethods,
    String mainCityName,
    Integer birthYear,
    LocalDate birthDate,
    String gender,
    Instant joinedAt,
    String status,
    Instant purgeAfter,
    String lockReason,
    Instant lockedAt) {}
