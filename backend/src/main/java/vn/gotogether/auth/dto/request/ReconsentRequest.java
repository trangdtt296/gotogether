package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;
import java.util.List;

/** Phiên bản văn bản người dùng đã tích đồng ý (APP-07 A8). */
public record ReconsentRequest(@NotEmpty @Size(max = 10) List<Long> documentIds) {}
