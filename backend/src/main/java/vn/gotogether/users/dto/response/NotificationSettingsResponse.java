package vn.gotogether.users.dto.response;

/** 4 công tắc thông báo (APP-42 BR-01). */
public record NotificationSettingsResponse(
    boolean newMission, boolean groupActivity, boolean proposalBadgeVoucher, boolean eventTicket) {}
