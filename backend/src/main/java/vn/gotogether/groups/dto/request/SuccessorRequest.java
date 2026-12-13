package vn.gotogether.groups.dto.request;

/** Người nhận quyền trưởng nhóm (APP-16 A3, A6). {@code null} khi người rời không phải chọn. */
public record SuccessorRequest(Long userId) {}
