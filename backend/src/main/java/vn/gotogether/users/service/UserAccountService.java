package vn.gotogether.users.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupAccountApi;
import vn.gotogether.settings.api.ReservedUsernameApi;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.domain.AccountDeletionRequest;
import vn.gotogether.users.domain.AppUser;
import vn.gotogether.users.domain.UserConsent;
import vn.gotogether.users.domain.UserIdentity;
import vn.gotogether.users.repository.AccountDeletionRequestRepository;
import vn.gotogether.users.repository.AppUserRepository;
import vn.gotogether.users.repository.UserConsentRepository;
import vn.gotogether.users.repository.UserIdentityRepository;

/** Cài đặt {@link UserAccountApi}. Chạy trong giao dịch của bên gọi (module auth). */
@Service
@RequiredArgsConstructor
@Transactional(propagation = Propagation.MANDATORY)
class UserAccountService implements UserAccountApi {

  private final AppUserRepository users;
  private final UserIdentityRepository identities;
  private final UserConsentRepository consents;
  private final AccountDeletionRequestRepository deletions;
  private final GroupAccountApi groups;
  private final AccountPurgeService purges;
  private final ReservedUsernameApi reservedUsernames;
  private final Clock clock;
  private final UsernameGenerator usernameGenerator = new UsernameGenerator();

  @Override
  public Optional<LoginAccount> findForPasswordLogin(String identifier) {
    // APP-03 BR-02: có @ thì là email, không có thì là tên đăng nhập
    Optional<AppUser> user =
        identifier.indexOf('@') >= 0
            ? users.lockByEmailNormalized(identifier)
            : users.lockByUsername(identifier);
    return user.filter(this::notExpired).map(this::toAccount);
  }

  @Override
  public Optional<LoginAccount> findByIdentity(IdentityProvider provider, String subject) {
    return identities
        .findByProviderAndProviderSubject(provider, subject)
        .flatMap(i -> users.findById(i.getUserId()))
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .filter(this::notExpired)
        .map(this::toAccount);
  }

  @Override
  public Optional<LoginAccount> findByEmailNormalized(String emailNormalized) {
    return users
        .findActiveByEmailNormalized(emailNormalized)
        .filter(this::notExpired)
        .map(this::toAccount);
  }

  /**
   * APP-03 BR-15, APP-49 BR-12 (QĐ-82): tài khoản đã hết 30 ngày chờ xóa coi như không tồn tại; xóa
   * vĩnh viễn ngay lúc có người đăng nhập / đăng ký bằng nó, không chờ admin dọn.
   */
  private boolean notExpired(AppUser u) {
    return u.getStatus() != AccountStatus.PENDING_DELETION || !purges.purgeIfExpired(u.getId());
  }

  @Override
  public Optional<LoginAccount> lockById(long userId) {
    return users.lockActiveById(userId).map(this::toAccount);
  }

  @Override
  public void updatePasswordFailures(long userId, int failedCount, Instant lockedUntil) {
    AppUser u = load(userId);
    u.setFailedPasswordCount(failedCount);
    u.setPasswordLockedUntil(lockedUntil);
  }

  @Override
  public void markLoggedIn(long userId, Instant now, boolean resetFailures) {
    AppUser u = load(userId);
    u.setLastActiveAt(now);
    if (resetFailures) {
      u.setFailedPasswordCount(0);
      u.setPasswordLockedUntil(null);
    }
  }

  @Override
  public void resetPassword(long userId, String passwordHash) {
    AppUser u = load(userId);
    u.setPasswordHash(passwordHash);
    // BR-05 (APP-50), BR-06 (APP-48): gỡ khóa tạm do sai mật khẩu
    u.setFailedPasswordCount(0);
    u.setPasswordLockedUntil(null);
  }

  @Override
  public void linkIdentity(
      long userId, IdentityProvider provider, String subject, String providerEmail) {
    // BR-06: mỗi tài khoản chỉ có 1 liên kết cho mỗi nhà cung cấp
    if (identities.existsByUserIdAndProvider(userId, provider)) {
      return;
    }
    UserIdentity i = new UserIdentity();
    i.setUserId(userId);
    i.setProvider(provider);
    i.setProviderSubject(subject);
    i.setProviderEmail(providerEmail);
    i.setLinkedAt(Instant.now(clock));
    identities.save(i);
  }

  @Override
  public LoginAccount createSocialAccount(NewSocialAccount account) {
    AppUser u = new AppUser();
    // BR-07: không có mật khẩu, tên đăng nhập do hệ thống tạo
    u.setUsername(
        usernameGenerator.generate(
            account.email(),
            name -> users.existsByUsername(name) || reservedUsernames.isReserved(name)));
    u.setEmail(account.email());
    u.setEmailNormalized(account.emailNormalized());
    u.setStatus(AccountStatus.ACTIVE);
    u.setDisplayName(truncate(account.displayName(), 30));
    u.setAvatarUrl(truncate(account.avatarUrl(), 500));
    users.save(u);

    linkIdentity(u.getId(), account.provider(), account.subject(), account.email());

    // BR-10: lưu phiên bản từng văn bản, thời điểm đồng ý, kênh đăng ký
    for (Long docId : account.consentDocumentIds()) {
      UserConsent c = new UserConsent();
      c.setUserId(u.getId());
      c.setDocumentVersionId(docId);
      c.setSource(UserConsent.Source.SOCIAL_SIGNUP);
      c.setConsentedAt(account.consentedAt());
      c.setIpAddress(account.ipAddress());
      c.setCreatedAt(account.consentedAt());
      consents.save(c);
    }
    return toAccount(u);
  }

  @Override
  public UsernameAvailability checkUsername(String username) {
    // BR-02: tên dành riêng báo riêng (MSG-52-04), không kèm gợi ý
    if (reservedUsernames.isReserved(username)) {
      return UsernameAvailability.RESERVED;
    }
    return users.existsByUsername(username)
        ? UsernameAvailability.TAKEN
        : UsernameAvailability.AVAILABLE;
  }

  @Override
  public List<String> suggestUsernames(String username, int count) {
    return usernameGenerator.suggest(
        username,
        count,
        name -> users.existsByUsername(name) || reservedUsernames.isReserved(name));
  }

  @Override
  public LoginAccount createEmailAccount(NewEmailAccount account) {
    AppUser u = new AppUser();
    u.setUsername(account.username());
    u.setEmail(account.email());
    u.setEmailNormalized(account.emailNormalized());
    u.setPasswordHash(account.passwordHash());
    // BR-07: luôn "Đang hoạt động", không có trạng thái "Chưa kích hoạt"
    u.setStatus(AccountStatus.ACTIVE);
    // Ném lỗi ràng buộc duy nhất ngay tại đây nếu có người vừa lấy tên / email (V-03, V-07)
    users.saveAndFlush(u);

    // BR-10 của APP-03: lưu phiên bản từng văn bản, thời điểm đồng ý
    for (Long docId : account.consentDocumentIds()) {
      UserConsent c = new UserConsent();
      c.setUserId(u.getId());
      c.setDocumentVersionId(docId);
      c.setSource(UserConsent.Source.REGISTER);
      c.setConsentedAt(account.consentedAt());
      c.setIpAddress(account.ipAddress());
      c.setCreatedAt(account.consentedAt());
      consents.save(c);
    }
    return toAccount(u);
  }

  @Override
  public void cancelDeletion(long userId, Instant now) {
    AppUser u = load(userId);
    if (u.getStatus() != AccountStatus.PENDING_DELETION) {
      return;
    }
    u.setStatus(AccountStatus.ACTIVE);
    u.setDeletionRequestedAt(null);
    deletions
        .findFirstByUserIdAndStatusOrderByRequestedAtDesc(userId, AccountDeletionRequest.PENDING)
        .ifPresent(
            r -> {
              r.setStatus(AccountDeletionRequest.CANCELLED);
              r.setCancelledAt(now);
            });
  }

  @Override
  public void requestDeletion(long userId, DeletionSource source, Instant now, Instant purgeAfter) {
    AppUser u = load(userId);
    u.setStatus(AccountStatus.PENDING_DELETION);
    u.setDeletionRequestedAt(now);
    AccountDeletionRequest r = new AccountDeletionRequest();
    r.setUserId(userId);
    r.setEmailNormalized(u.getEmailNormalized());
    r.setSource(source.name());
    r.setStatus(AccountDeletionRequest.PENDING);
    r.setRequestedAt(now);
    r.setPurgeAfter(purgeAfter);
    deletions.save(r);
    // APP-16 BR-08: quyền trưởng nhóm chuyển ngay, người dùng vẫn giữ chỗ trong nhóm 30 ngày
    groups.handOverLeadership(userId);
  }

  @Override
  public Optional<LinkedIdentity> findIdentity(long userId, IdentityProvider provider) {
    return identities.findByUserIdAndProvider(userId, provider).map(UserAccountService::toLinked);
  }

  @Override
  public int countIdentities(long userId) {
    return identities.findByUserId(userId).size();
  }

  @Override
  public void unlinkIdentity(long userId, IdentityProvider provider) {
    identities.findByUserIdAndProvider(userId, provider).ifPresent(identities::delete);
  }

  private static LinkedIdentity toLinked(UserIdentity i) {
    return new LinkedIdentity(
        i.getUserId(), i.getProvider(), i.getProviderSubject(), i.getProviderEmail());
  }

  @Override
  @Transactional(readOnly = true)
  public Optional<UserProfile> findProfile(long userId) {
    return users
        .findById(userId)
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .map(
            u ->
                new UserProfile(
                    u.getDisplayName(),
                    u.getMainCityId(),
                    u.getStatus(),
                    u.getProfileCompletedAt() != null));
  }

  @Override
  @Transactional(readOnly = true)
  public Set<Long> consentedDocumentIds(long userId) {
    return consents.findDocumentVersionIds(userId);
  }

  @Override
  @Transactional
  public void recordReconsent(long userId, List<Long> documentIds, Instant now, String ipAddress) {
    Set<Long> consented = consents.findDocumentVersionIds(userId);
    for (Long docId : documentIds) {
      if (consented.contains(docId)) {
        continue;
      }
      UserConsent c = new UserConsent();
      c.setUserId(userId);
      c.setDocumentVersionId(docId);
      c.setSource(UserConsent.Source.RECONSENT);
      c.setConsentedAt(now);
      c.setIpAddress(ipAddress);
      c.setCreatedAt(now);
      consents.save(c);
    }
  }

  private AppUser load(long userId) {
    return users
        .findById(userId)
        .orElseThrow(() -> new IllegalStateException("Không có tài khoản " + userId));
  }

  private LoginAccount toAccount(AppUser u) {
    Instant purgeAfter =
        u.getStatus() == AccountStatus.PENDING_DELETION
            ? deletions
                .findFirstByUserIdAndStatusOrderByRequestedAtDesc(
                    u.getId(), AccountDeletionRequest.PENDING)
                .map(AccountDeletionRequest::getPurgeAfter)
                .orElse(null)
            : null;
    return new LoginAccount(
        u.getId(),
        u.getUsername(),
        u.getEmail(),
        u.getPasswordHash(),
        u.getStatus(),
        u.getFailedPasswordCount(),
        u.getPasswordLockedUntil(),
        u.getProfileCompletedAt() != null,
        purgeAfter);
  }

  private static String truncate(String value, int max) {
    return value == null || value.length() <= max ? value : value.substring(0, max);
  }
}
