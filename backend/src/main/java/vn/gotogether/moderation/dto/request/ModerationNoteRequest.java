package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.Size;

/** Ghi chú nội bộ (ADM-15 STT 4); trống là xóa ghi chú. */
public record ModerationNoteRequest(@Size(max = 500) String note) {}
