package vn.gotogether.auth.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.media.Schema.RequiredMode;
import java.time.Instant;

/** Một dòng nhật ký quản trị (ADM-25 luồng chính bước 1). */
public record AuditLogResponse(
    @Schema(requiredMode = RequiredMode.REQUIRED) long id,
    @Schema(requiredMode = RequiredMode.REQUIRED) Instant occurredAt,
    @Schema(requiredMode = RequiredMode.REQUIRED) String actor,
    String actorRole,
    String ipAddress,
    @Schema(requiredMode = RequiredMode.REQUIRED) String action,
    String targetType,
    String targetId,
    String targetName,
    String oldValue,
    String newValue,
    String reason) {}
