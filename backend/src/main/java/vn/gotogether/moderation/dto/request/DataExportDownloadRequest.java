package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Mã trong link tải bản sao dữ liệu (ADM-24 BR-09). */
public record DataExportDownloadRequest(@NotNull @Size(max = 200) String token) {}
