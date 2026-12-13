package vn.gotogether.users.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.HexFormat;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.domain.AppUser;
import vn.gotogether.users.domain.DisplayNamePolicy;
import vn.gotogether.users.domain.UserIdentity;
import vn.gotogether.users.dto.request.CompleteProfileRequest;
import vn.gotogether.users.dto.request.CompleteProfileRequest.AvatarAction;
import vn.gotogether.users.dto.request.UpdateProfileRequest;
import vn.gotogether.users.dto.response.AccountSummaryResponse;
import vn.gotogether.users.dto.response.MeOverviewResponse;
import vn.gotogether.users.dto.response.ProfileResponse;
import vn.gotogether.users.dto.response.ProfileResponse.SignupMethod;
import vn.gotogether.users.repository.AppUserRepository;
import vn.gotogether.users.repository.UserIdentityRepository;

/**
 * Tạo hồ sơ ở lần đăng nhập đầu (APP-05). Mọi kiểm tra làm lại ở đây, không tin kết quả của app.
 */
@Service
@RequiredArgsConstructor
public class ProfileService {

  /**
   * QĐ-09, BR-03: người dùng phải từ đủ 16 tuổi. Quy định pháp lý (NĐ 13/2023), không phải tham số
   * vận hành nên không nằm ở ADM-22.
   */
  static final int MIN_AGE = 16;

  /** BR-03, V-06: tuổi không quá 100. */
  static final int MAX_AGE = 100;

  /** BR-05, V-08: ảnh đại diện tối đa 10 MB. */
  static final long MAX_AVATAR_BYTES = 10L * 1024 * 1024;

  /** Khóa ảnh đại diện do {@link #uploadAvatar} cấp: không chứa thông tin cá nhân (NFR-06). */
  private static final Pattern AVATAR_KEY =
      Pattern.compile("avatars/\\d{4}/\\d{2}/[0-9a-f]{32}\\.(jpg|png|heic)");

  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private static final Set<String> HEIC_BRANDS =
      Set.of("heic", "heix", "hevc", "hevx", "mif1", "msf1");

  private final AppUserRepository users;
  private final UserIdentityRepository identities;
  private final CityApi cities;
  private final GroupApi groups;
  private final FileStorage storage;
  private final BirthDateCipher birthDateCipher;
  private final Clock clock;

  /** Hồ sơ hiện tại; trước khi hoàn tất chỉ có tên, ảnh điền sẵn từ Google (BR-06, A2). */
  @Transactional(readOnly = true)
  public ProfileResponse get(long userId) {
    return toResponse(load(userId));
  }

  /**
   * Tab "Tôi" (APP-40): tên, ảnh, thành phố chính, ngày tham gia và 3 ô số. Ngày sinh, giới tính
   * không có ở đây (BR-01). Module tem chưa có nên số tem và huy hiệu trả 0 (E3); nối số thật khi
   * có APP-22.
   */
  @Transactional(readOnly = true)
  public MeOverviewResponse overview(long userId) {
    AppUser u = load(userId);
    String cityName =
        u.getMainCityId() == null
            ? null
            : cities.find(u.getMainCityId()).map(CityApi.CitySummary::name).orElse(null);
    return new MeOverviewResponse(
        u.getDisplayName(),
        avatarViewUrl(u.getAvatarUrl()),
        cityName,
        u.getCreatedAt(),
        0,
        groups.countActiveGroups(userId),
        0);
  }

  /** Mục Tài khoản ở APP-42 (STT 2): tên đăng nhập, email, đã có mật khẩu chưa (BR-09). */
  @Transactional(readOnly = true)
  public AccountSummaryResponse account(long userId) {
    return users
        .findById(userId)
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .map(
            u -> {
              List<UserIdentity> linked = identities.findByUserId(u.getId());
              UserIdentity google =
                  linked.stream()
                      .filter(i -> i.getProvider() == IdentityProvider.GOOGLE)
                      .findFirst()
                      .orElse(null);
              return new AccountSummaryResponse(
                  u.getUsername(),
                  u.getEmail(),
                  u.getPasswordHash() != null,
                  google != null,
                  google == null ? null : google.getProviderEmail(),
                  linked.size());
            })
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
  }

  /**
   * Tải ảnh đại diện lên ngay khi chọn (A1 bước 2). App đã cắt vuông ở giữa và nén (BR-05); máy chủ
   * kiểm tra định dạng theo nội dung file và dung lượng (V-08). Ảnh chỉ gắn vào hồ sơ khi lưu hồ
   * sơ.
   */
  @Transactional(readOnly = true)
  public String uploadAvatar(long userId, MultipartFile file) {
    load(userId);
    if (file == null || file.isEmpty() || file.getSize() > MAX_AVATAR_BYTES) {
      throw new BusinessException(MsgCode.MSG_05_08);
    }
    ImageType type = detect(file).orElseThrow(() -> new BusinessException(MsgCode.MSG_05_08));
    String key =
        "avatars/"
            + YearMonth.now(clock).format(KEY_MONTH)
            + "/"
            + HexFormat.of().formatHex(randomBytes())
            + "."
            + type.extension;
    try (InputStream in = file.getInputStream()) {
      return storage.save(key, in, file.getSize(), type.contentType);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  /** Lưu hồ sơ khi bấm "Tiếp tục" (AC-08, BR-07): hồ sơ hoàn tất khi đủ 4 thông tin (BR-01). */
  @Transactional
  public ProfileResponse complete(long userId, CompleteProfileRequest req) {
    AppUser user = load(userId);
    if (user.getProfileCompletedAt() != null) {
      // BR-03: ngày sinh khóa sau khi lưu; sửa hồ sơ ở APP-41 (BR-08)
      throw new ApiException(ErrorCode.CONFLICT, "Hồ sơ đã được tạo.");
    }

    String displayName = DisplayNamePolicy.normalize(req.displayName());
    MsgCode nameError = DisplayNamePolicy.check(displayName);
    if (nameError != null) {
      throw new BusinessException(nameError); // V-01, V-02, V-03
    }
    LocalDate birthDate = checkBirthDate(req.birthDate());
    if (req.gender() == null) {
      throw new BusinessException(MsgCode.MSG_05_12); // V-09, BR-10
    }
    if (req.mainCityId() == null || !cities.exists(req.mainCityId())) {
      throw new BusinessException(MsgCode.MSG_05_07); // V-07, BR-04
    }

    user.setDisplayName(displayName);
    user.setBirthDateEnc(birthDateCipher.encrypt(birthDate)); // BR-03, NFR-06
    user.setBirthYear((short) birthDate.getYear());
    user.setGender(req.gender());
    user.setMainCityId(req.mainCityId());
    applyAvatar(user, req.avatarAction(), req.avatarKey());
    user.setProfileCompletedAt(Instant.now(clock));
    return toResponse(user);
  }

  /**
   * Sửa hồ sơ ở APP-41: tên, giới tính, thành phố chính, ảnh. Ngày sinh không đổi được (BR-04,
   * QĐ-48). Hồ sơ chưa hoàn tất thì phải tạo ở APP-05 trước.
   */
  @Transactional
  public ProfileResponse update(long userId, UpdateProfileRequest req) {
    AppUser user = load(userId);
    if (user.getProfileCompletedAt() == null) {
      throw new ApiException(ErrorCode.CONFLICT, "Hồ sơ chưa được tạo.");
    }
    String displayName = DisplayNamePolicy.normalize(req.displayName());
    MsgCode nameError = DisplayNamePolicy.check(displayName);
    if (nameError != null) {
      throw new BusinessException(nameError); // V-01, V-02, V-03
    }
    if (req.gender() == null) {
      throw new BusinessException(MsgCode.MSG_05_12); // V-09
    }
    if (req.mainCityId() == null || !cities.exists(req.mainCityId())) {
      throw new BusinessException(MsgCode.MSG_05_07); // V-07
    }
    user.setDisplayName(displayName);
    user.setGender(req.gender());
    user.setMainCityId(req.mainCityId());
    applyAvatar(user, req.avatarAction(), req.avatarKey());
    return toResponse(user);
  }

  /** V-05, V-06, V-11 (BR-03, BR-11): tuổi tính theo ngày giờ Việt Nam của máy chủ (QĐ-50). */
  private LocalDate checkBirthDate(LocalDate birthDate) {
    if (birthDate == null) {
      throw new BusinessException(MsgCode.MSG_05_05);
    }
    LocalDate today = LocalDate.now(clock);
    if (birthDate.isAfter(today) || birthDate.isBefore(today.minusYears(MAX_AGE))) {
      throw new BusinessException(MsgCode.MSG_05_06);
    }
    if (birthDate.isAfter(today.minusYears(MIN_AGE))) {
      // BR-11: chưa đủ 16 tuổi thì không lưu hồ sơ. MVP chỉ chặn, chưa khóa tài khoản / xóa dữ liệu
      // (quyết định ngày 05/12/2026, docs/ba-notes.md)
      throw new BusinessException(MsgCode.MSG_05_13);
    }
    return birthDate;
  }

  private void applyAvatar(AppUser user, AvatarAction action, String avatarKey) {
    if (action == null || action == AvatarAction.KEEP) {
      return;
    }
    if (action == AvatarAction.REMOVE) {
      user.setAvatarUrl(null); // AC-03, A1 bước 4
      return;
    }
    // Khóa phải do máy chủ cấp ở uploadAvatar (mã ngẫu nhiên 128 bit, không đoán được)
    if (avatarKey == null || !AVATAR_KEY.matcher(avatarKey).matches()) {
      throw new ApiException(ErrorCode.VALIDATION, "Ảnh đại diện không hợp lệ.");
    }
    user.setAvatarUrl(avatarKey);
  }

  private ProfileResponse toResponse(AppUser u) {
    String avatar = u.getAvatarUrl();
    LocalDate birthDate =
        u.getBirthDateEnc() == null ? null : birthDateCipher.decrypt(u.getBirthDateEnc());
    return new ProfileResponse(
        u.getDisplayName(),
        avatarViewUrl(avatar),
        avatar != null && !avatar.isBlank(),
        birthDate,
        u.getGender(),
        u.getMainCityId(),
        signupMethod(u),
        u.getProfileCompletedAt() != null);
  }

  /** Ảnh Google là địa chỉ đầy đủ; ảnh đã tải lên là khóa file, xem qua CDN nếu có. */
  private String avatarViewUrl(String avatar) {
    if (avatar == null || avatar.isBlank()) {
      return null;
    }
    if (avatar.startsWith("https://") || avatar.startsWith("http://")) {
      return avatar;
    }
    return storage.publicUrl(avatar).orElse(null);
  }

  /**
   * Có mật khẩu là đăng ký bằng email (APP-49, APP-52); không có thì theo liên kết Google / Apple.
   */
  private SignupMethod signupMethod(AppUser u) {
    if (u.getPasswordHash() != null) {
      return SignupMethod.EMAIL_PASSWORD;
    }
    List<UserIdentity> linked = identities.findByUserId(u.getId());
    if (linked.stream().anyMatch(i -> i.getProvider() == IdentityProvider.GOOGLE)) {
      return SignupMethod.GOOGLE;
    }
    return linked.isEmpty() ? SignupMethod.EMAIL_PASSWORD : SignupMethod.APPLE;
  }

  private AppUser load(long userId) {
    return users
        .findById(userId)
        .filter(u -> u.getStatus() == AccountStatus.ACTIVE)
        .orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND));
  }

  private static byte[] randomBytes() {
    UUID id = UUID.randomUUID();
    return ByteBuffer.allocate(16)
        .putLong(id.getMostSignificantBits())
        .putLong(id.getLeastSignificantBits())
        .array();
  }

  /** Nhận diện JPG, PNG, HEIC theo vài byte đầu file, không tin tên file / Content-Type (V-08). */
  private static Optional<ImageType> detect(MultipartFile file) {
    byte[] head = new byte[12];
    int read;
    try (InputStream in = file.getInputStream()) {
      read = in.readNBytes(head, 0, head.length);
    } catch (IOException e) {
      return Optional.empty();
    }
    if (read >= 3
        && (head[0] & 0xFF) == 0xFF
        && (head[1] & 0xFF) == 0xD8
        && (head[2] & 0xFF) == 0xFF) {
      return Optional.of(ImageType.JPEG);
    }
    if (read >= 8
        && (head[0] & 0xFF) == 0x89
        && head[1] == 'P'
        && head[2] == 'N'
        && head[3] == 'G') {
      return Optional.of(ImageType.PNG);
    }
    if (read >= 12 && head[4] == 'f' && head[5] == 't' && head[6] == 'y' && head[7] == 'p') {
      String brand = new String(head, 8, 4, StandardCharsets.US_ASCII);
      if (HEIC_BRANDS.contains(brand)) {
        return Optional.of(ImageType.HEIC);
      }
    }
    return Optional.empty();
  }

  private enum ImageType {
    JPEG("jpg", "image/jpeg"),
    PNG("png", "image/png"),
    HEIC("heic", "image/heic");

    private final String extension;
    private final String contentType;

    ImageType(String extension, String contentType) {
      this.extension = extension;
      this.contentType = contentType;
    }
  }
}
