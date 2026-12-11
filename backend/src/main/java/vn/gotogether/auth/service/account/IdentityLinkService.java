package vn.gotogether.auth.service.account;

import java.util.Objects;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.login.SocialTokenVerifier;
import vn.gotogether.auth.service.login.SocialTokenVerifier.SocialProfile;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LinkedIdentity;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/** Liên kết / hủy liên kết Google ở APP-42 (A1, A4). Apple tạm bỏ (quyết định 08/12/2026). */
@Service
@RequiredArgsConstructor
public class IdentityLinkService {

  private final SocialTokenVerifier tokenVerifier;
  private final UserAccountApi users;
  private final SecurityEventLogger securityEvents;

  /** AC-02, A1: liên kết tài khoản Google có email trùng email tài khoản (BR-02). */
  @Transactional
  public void linkGoogle(long userId, String idToken, LoginContext ctx) {
    LoginAccount account = active(userId);
    // V-09 của APP-03: token Google không hợp lệ thì báo MSG-03-07
    SocialProfile profile = tokenVerifier.verify(IdentityProvider.GOOGLE, idToken);

    Optional<LoginAccount> owner = users.findByIdentity(IdentityProvider.GOOGLE, profile.subject());
    if (owner.isPresent()) {
      if (owner.get().id() == userId) {
        return; // Đã liên kết đúng tài khoản này
      }
      throw notLinkable(); // BR-02: tài khoản Google đã thuộc tài khoản khác
    }
    // BR-02: email Google (chuẩn hóa) phải trùng email tài khoản và đã được Google xác minh
    String googleEmail = EmailNormalizer.normalize(profile.email());
    String accountEmail =
        account.email() == null ? null : EmailNormalizer.normalize(account.email());
    if (!profile.emailVerified()
        || googleEmail == null
        || !Objects.equals(googleEmail, accountEmail)) {
      throw notLinkable();
    }
    // Mỗi tài khoản chỉ 1 liên kết Google: đã gắn tài khoản Google khác thì phải hủy trước
    if (users.findIdentity(userId, IdentityProvider.GOOGLE).isPresent()) {
      throw notLinkable();
    }
    users.linkIdentity(userId, IdentityProvider.GOOGLE, profile.subject(), profile.email());
    securityEvents.log(SecurityEventType.SOCIAL_IDENTITY_LINK_ADDED, userId, null, ctx, null);
  }

  /** AC-05, A4: hủy liên kết Google; phải còn ít nhất 1 cách đăng nhập (BR-02, MSG-42-07). */
  @Transactional
  public void unlinkGoogle(long userId, LoginContext ctx) {
    LoginAccount account = active(userId);
    Optional<LinkedIdentity> google = users.findIdentity(userId, IdentityProvider.GOOGLE);
    if (google.isEmpty()) {
      return;
    }
    if (account.passwordHash() == null && users.countIdentities(userId) <= 1) {
      throw new BusinessException(MsgCode.MSG_42_07, HttpStatus.CONFLICT);
    }
    users.unlinkIdentity(userId, IdentityProvider.GOOGLE);
    securityEvents.log(SecurityEventType.SOCIAL_IDENTITY_UNLINKED, userId, null, ctx, null);
  }

  private LoginAccount active(long userId) {
    return users
        .lockById(userId)
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
  }

  private static BusinessException notLinkable() {
    return new BusinessException(MsgCode.MSG_42_02, HttpStatus.CONFLICT);
  }
}
