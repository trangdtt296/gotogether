package vn.gotogether.missions.dto.request;

import jakarta.validation.constraints.NotNull;

/** ADM-03 A1: thành phố đích của bản nhân bản. */
public record CloneMissionRequest(@NotNull Long cityId) {}
