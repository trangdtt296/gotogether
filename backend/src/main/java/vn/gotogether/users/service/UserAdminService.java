package vn.gotogether.users.service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupAccountApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.api.UserAdminApi;
import vn.gotogether.users.domain.AccountDeletionRequest;
import vn.gotogether.users.domain.AppUser;
import vn.gotogether.users.domain.UserIdentity;
import vn.gotogether.users.repository.AccountDeletionRequestRepository;
import vn.gotogether.users.repository.AppUserRepository;
import vn.gotogether.users.repository.UserIdentityRepository;

/** Cài đặt {@link UserAdminApi} (ADM-16). */
@Service
@RequiredArgsConstructor
class UserAdminService implements UserAdminApi {

  private final AppUserRepository users;
  private final UserIdentityRepository identities;
  private final AccountDeletionRequestRepository deletions;
  private final GroupAccountApi groups;
  private final ProfileService profiles;
  private final BirthDateCipher birthDateCipher;
  private final Clock clock;

  @Override
  @Transactional(readOnly = true)
  public Optional<UserRecord> find(long userId) {
    return users
        .findById(userId)
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .map(this::toRecord)
        // QĐ-82: hết 30 ngày chờ xóa thì coi như đã xóa dù chưa dọn dữ liệu
        .filter(r -> r.purgeAfter() == null || r.purgeAfter().isAfter(Instant.now(clock)));
  }

  @Override
  @Transactional
  public void lock(long userId) {
    AppUser u = locked(userId);
    // BR-04: đang chờ xóa chỉ được xem
    if (u.getStatus() != AccountStatus.ACTIVE) {
      throw conflict("Tài khoản không còn ở trạng thái đang hoạt động.");
    }
    u.setStatus(AccountStatus.LOCKED);
    users.saveAndFlush(u);
    groups.handOverLeadership(userId);
  }

  @Override
  @Transactional
  public void unlock(long userId) {
    AppUser u = locked(userId);
    if (u.getStatus() != AccountStatus.LOCKED) {
      throw conflict("Tài khoản không bị khóa.");
    }
    u.setStatus(AccountStatus.ACTIVE);
    users.saveAndFlush(u);
    groups.takeOverFromLockedLeader(userId);
  }

  @Override
  @Transactional
  public int changeBirthDate(long userId, LocalDate birthDate) {
    AppUser u = locked(userId);
    if (u.getStatus() == AccountStatus.PENDING_DELETION || u.getBirthYear() == null) {
      throw conflict("Không sửa được ngày sinh của tài khoản này.");
    }
    try {
      profiles.checkBirthDate(birthDate);
    } catch (BusinessException e) {
      // V-02
      throw e.getMsgCode() == MsgCode.MSG_05_13 ? new BusinessException(MsgCode.MSG_A16_02) : e;
    }
    int before = u.getBirthYear();
    u.setBirthDateEnc(birthDateCipher.encrypt(birthDate));
    u.setBirthYear((short) birthDate.getYear());
    users.saveAndFlush(u);
    return before;
  }

  private AppUser locked(long userId) {
    return users
        .lockActiveById(userId)
        .orElseThrow(() -> new NotFoundException("Người dùng không còn."));
  }

  private UserRecord toRecord(AppUser u) {
    List<IdentityProvider> linked =
        identities.findByUserId(u.getId()).stream().map(UserIdentity::getProvider).toList();
    Instant purgeAfter =
        u.getStatus() != AccountStatus.PENDING_DELETION
            ? null
            : deletions
                .findFirstByUserIdAndStatusOrderByRequestedAtDesc(
                    u.getId(), AccountDeletionRequest.PENDING)
                .map(AccountDeletionRequest::getPurgeAfter)
                .orElse(null);
    return new UserRecord(
        u.getId(),
        u.getUsername(),
        u.getEmail(),
        u.getDisplayName(),
        profiles.avatarViewUrl(u.getAvatarUrl()),
        u.getPasswordHash() != null,
        linked.contains(IdentityProvider.GOOGLE),
        linked.contains(IdentityProvider.APPLE),
        u.getMainCityId(),
        u.getBirthDateEnc() == null ? null : birthDateCipher.decrypt(u.getBirthDateEnc()),
        u.getGender() == null ? null : u.getGender().name(),
        u.getCreatedAt(),
        u.getStatus(),
        purgeAfter);
  }

  private static ApiException conflict(String message) {
    return new ApiException(ErrorCode.CONFLICT, message);
  }
}
