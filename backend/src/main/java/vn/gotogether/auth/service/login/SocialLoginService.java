package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Instant;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.LoginResult;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.login.LoginFinisher.LoginTrace;
import vn.gotogether.auth.service.login.SocialTokenVerifier.SocialProfile;
import vn.gotogether.settings.api.LegalDocumentApi;
import vn.gotogether.settings.api.LegalDocumentApi.LegalDocumentRef;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;
import vn.gotogether.users.api.UserAccountApi.NewSocialAccount;

/**
 * Đăng nhập / đăng ký nhanh bằng Google (A1) và Apple (A9) của APP-03, kèm bảng đồng ý điều khoản
 * khi tạo tài khoản mới (A10, BR-10).
 */
@Service
@RequiredArgsConstructor
public class SocialLoginService {

  private final SocialTokenVerifier tokenVerifier;
  private final UserAccountApi users;
  private final LegalDocumentApi legalDocuments;
  private final LoginThrottle throttle;
  private final LoginFinisher finisher;
  private final SecurityEventLogger logger;
  private final Clock clock;

  /**
   * @param consentDocumentIds phiên bản văn bản người dùng đã tích ở bảng đồng ý; {@code null} khi
   *     chưa hiện bảng
   * @param restore người dùng chọn khôi phục tài khoản đang chờ xóa (AC-13)
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public LoginOutcome login(
      IdentityProvider provider,
      String idToken,
      List<Long> consentDocumentIds,
      boolean restore,
      LoginContext ctx) {
    AttestationStatus attestation = throttle.checkAttestation(ctx, null);
    SocialProfile profile;
    try {
      profile = tokenVerifier.verify(provider, idToken);
    } catch (BusinessException e) {
      // V-09, E7: MSG-03-07
      logger.log(SecurityEventType.SOCIAL_LOGIN_FAILED, null, null, ctx, attestation);
      throw e;
    }
    String emailNormalized = EmailNormalizer.normalize(profile.email());
    LoginTrace trace = finisher.trace(emailNormalized, ctx, attestation);
    LoginMethod method =
        provider == IdentityProvider.GOOGLE ? LoginMethod.GOOGLE : LoginMethod.APPLE;

    Optional<LoginAccount> linked = users.findByIdentity(provider, profile.subject());
    if (linked.isPresent()) {
      return finisher.finish(linked.get(), method, restore, false, false, trace);
    }

    Optional<LoginAccount> sameEmail =
        emailNormalized == null ? Optional.empty() : users.findByEmailNormalized(emailNormalized);
    if (sameEmail.isPresent()) {
      // BR-06: email trùng tài khoản đã có thì đăng nhập vào đó và tự liên kết
      if (!profile.emailVerified()) {
        logger.log(SecurityEventType.SOCIAL_LOGIN_FAILED, null, emailNormalized, ctx, attestation);
        throw new BusinessException(MsgCode.MSG_03_07, HttpStatus.UNAUTHORIZED);
      }
      LoginAccount account = sameEmail.get();
      LoginOutcome outcome = finisher.finish(account, method, restore, false, false, trace);
      // Chỉ liên kết khi tài khoản đang hoạt động hoặc vừa khôi phục (BR-06)
      if (outcome.result() == LoginResult.SUCCESS) {
        users.linkIdentity(account.id(), provider, profile.subject(), profile.email());
        trace.log(SecurityEventType.SOCIAL_IDENTITY_LINKED, account.id());
      }
      return outcome;
    }

    // A1 bước 4, A9 bước 3: chưa có tài khoản thì cần đồng ý điều khoản trước khi tạo (A10)
    List<LegalDocumentRef> documents = legalDocuments.currentVersions();
    if (!acceptedAll(consentDocumentIds, documents)) {
      return LoginOutcome.consentRequired(documents);
    }
    Instant now = Instant.now(clock);
    LoginAccount created =
        users.createSocialAccount(
            new NewSocialAccount(
                provider,
                profile.subject(),
                profile.email(),
                emailNormalized,
                profile.name(),
                profile.avatarUrl(),
                documents.stream().map(LegalDocumentRef::id).toList(),
                now,
                ctx.ipAddress()));
    trace.log(SecurityEventType.SOCIAL_SIGNUP, created.id());
    if (created.status() != AccountStatus.ACTIVE) {
      throw new IllegalStateException("Tài khoản mới phải ở trạng thái ACTIVE");
    }
    return finisher.finish(created, method, false, false, true, trace);
  }

  /** BR-10: người dùng đã tích đủ mọi văn bản, đúng phiên bản đang hiệu lực. */
  private static boolean acceptedAll(List<Long> accepted, List<LegalDocumentRef> documents) {
    if (accepted == null) {
      return false;
    }
    return new HashSet<>(accepted)
        .containsAll(documents.stream().map(LegalDocumentRef::id).toList());
  }
}
