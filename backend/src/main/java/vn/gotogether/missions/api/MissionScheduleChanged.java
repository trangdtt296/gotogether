package vn.gotogether.missions.api;

import java.util.Set;

/** Lịch phát hành vừa xếp thêm hoặc gỡ các nhiệm vụ này (ADM-05). */
public record MissionScheduleChanged(Set<Long> missionIds) {}
