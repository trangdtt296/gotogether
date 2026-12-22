package vn.gotogether.auth.dto.request;

import vn.gotogether.auth.domain.OtpPurpose;

/** Luồng của APP-04: 1 – xác thực email đăng ký (APP-49), 2 – đặt lại mật khẩu (APP-48). */
public enum OtpFlow {
  REGISTER(OtpPurpose.REGISTER),
  RESET_PASSWORD(OtpPurpose.RESET_PASSWORD);

  private final OtpPurpose purpose;

  OtpFlow(OtpPurpose purpose) {
    this.purpose = purpose;
  }

  public OtpPurpose purpose() {
    return purpose;
  }
}
