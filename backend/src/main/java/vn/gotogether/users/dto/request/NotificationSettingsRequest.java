package vn.gotogether.users.dto.request;

import jakarta.validation.constraints.NotNull;

/** Trạng thái đủ 4 công tắc sau khi người dùng gạt 1 công tắc (APP-42 AC-01, BR-01). */
public record NotificationSettingsRequest(
    @NotNull Boolean newMission,
    @NotNull Boolean groupActivity,
    @NotNull Boolean proposalBadgeVoucher,
    @NotNull Boolean eventTicket) {}
