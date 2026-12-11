package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Liên kết Google ở APP-42 (AC-02).
 *
 * @param idToken ID token Google (không ghi log)
 */
public record LinkGoogleRequest(
    @NotBlank @Size(max = 4096) String idToken, @NotNull @Valid LoginDeviceRequest device) {}
