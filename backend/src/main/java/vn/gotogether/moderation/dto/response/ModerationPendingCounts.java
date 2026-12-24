package vn.gotogether.moderation.dto.response;

/** Số mục chờ xử lý của mỗi tab (ADM-15 luồng chính 1). */
public record ModerationPendingCounts(long userReports, long photoRemovals) {}
