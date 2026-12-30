package vn.gotogether.settings.api;

import java.util.Arrays;
import java.util.Map;
import java.util.Optional;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Danh sách tham số hệ thống chỉnh ở ADM-22 (QĐ-47): khóa trong bảng {@code system_parameter}, kiểu
 * giá trị và giá trị mặc định theo SRS.
 *
 * <p>Giá trị mặc định chỉ dùng khi bảng thiếu dòng hoặc giá trị hỏng (có ghi log cảnh báo); giá trị
 * thật luôn đọc từ database. Mặc định ở đây phải khớp dữ liệu nền Liquibase ({@code
 * settings/*-seed-*.sql}), có test {@code ParamKeySeedConsistencyTest} kiểm tra.
 */
public enum ParamKey {
  // --- Xác thực (APP-03, APP-04, APP-48 tới APP-52, ADM-01)
  /** Số lần sai mật khẩu tối đa trước khi khóa tạm (app và admin). */
  AUTH_PASSWORD_MAX_FAILURES("auth.password.max_failures", ParamValueType.INT, "5"),
  /** Từ lần sai mật khẩu thứ mấy thì báo số lần thử còn lại (MSG-03-05, APP-03 E2). */
  AUTH_PASSWORD_WARN_FROM("auth.password.warn_from", ParamValueType.INT, "3"),
  /** Thời gian khóa tạm sau khi sai mật khẩu quá số lần (phút). */
  AUTH_PASSWORD_LOCK_MINUTES("auth.password.lock_minutes", ParamValueType.INT, "15"),
  /** Số lần đăng nhập thất bại tối đa mỗi IP trong cửa sổ. */
  AUTH_IP_MAX_FAILURES("auth.ip.max_failures", ParamValueType.INT, "50"),
  /** Số lần đăng nhập thất bại tối đa mỗi thiết bị trong cửa sổ. */
  AUTH_DEVICE_MAX_FAILURES("auth.device.max_failures", ParamValueType.INT, "10"),
  /** Cửa sổ đếm đăng nhập thất bại theo IP và theo thiết bị (phút). */
  AUTH_IP_WINDOW_MINUTES("auth.ip.window_minutes", ParamValueType.INT, "15"),
  /** Ngưỡng riêng của thiết bị không hỗ trợ xác thực ứng dụng, không áp cho cả IP. */
  AUTH_UNATTESTED_MAX_FAILURES("auth.unattested.max_failures", ParamValueType.INT, "5"),
  /** Số lần kiểm tra tên đăng nhập mỗi phút mỗi thiết bị. */
  AUTH_USERNAME_CHECK_PER_MINUTE("auth.username_check.per_minute", ParamValueType.INT, "5"),
  /** Số email cảnh báo khóa tạm tối đa mỗi giờ. */
  AUTH_LOCK_EMAIL_PER_HOUR("auth.lock_email.per_hour", ParamValueType.INT, "1"),
  /** Thời hạn mã OTP (phút). */
  AUTH_OTP_TTL_MINUTES("auth.otp.ttl_minutes", ParamValueType.INT, "5"),
  /** Số lần nhập sai tối đa cho một mã OTP. */
  AUTH_OTP_MAX_ATTEMPTS("auth.otp.max_attempts", ParamValueType.INT, "5"),
  /** Thời gian chờ trước khi gửi lại mã (giây). */
  AUTH_OTP_RESEND_SECONDS("auth.otp.resend_seconds", ParamValueType.INT, "60"),
  /** Số lần gửi mã tối đa mỗi email trong cửa sổ. */
  AUTH_OTP_SEND_LIMIT("auth.otp.send_limit", ParamValueType.INT, "5"),
  /** Cửa sổ trượt đếm số lần gửi mã (phút). */
  AUTH_OTP_SEND_WINDOW_MINUTES("auth.otp.send_window_minutes", ParamValueType.INT, "60"),
  /** Số lần gửi mã tối đa mỗi địa chỉ IP trong cửa sổ (BR-03 của APP-04, QĐ-73). */
  AUTH_OTP_IP_SEND_LIMIT("auth.otp.ip_send_limit", ParamValueType.INT, "20"),
  /** Số lần gửi mã tối đa mỗi thiết bị trong cửa sổ (BR-03 của APP-04, QĐ-73). */
  AUTH_OTP_DEVICE_SEND_LIMIT("auth.otp.device_send_limit", ParamValueType.INT, "10"),
  /** Hiệu lực phiên đặt lại mật khẩu sau khi mã đúng (phút). */
  AUTH_RESET_SESSION_MINUTES("auth.reset_session.minutes", ParamValueType.INT, "10"),
  /** Hiệu lực phiên đăng ký sau khi mã đúng (phút). */
  AUTH_REGISTER_SESSION_MINUTES("auth.register_session.minutes", ParamValueType.INT, "30"),
  /** Phiên đăng nhập app hết hạn sau số ngày không hoạt động. */
  AUTH_SESSION_IDLE_DAYS("auth.session.idle_days", ParamValueType.INT, "90"),

  // --- Nhiệm vụ (APP-17 tới APP-19, ADM-04)
  /** Bán kính check-in mặc định {ban_kinh} (m). */
  MISSION_DEFAULT_RADIUS_M("mission.default_radius_m", ParamValueType.INT, "100"),
  /** Sai số vị trí tối đa khi check-in (m) (V-02 của APP-17). */
  MISSION_CHECKIN_MAX_ACCURACY_M("mission.checkin_max_accuracy_m", ParamValueType.INT, "50"),
  /** Thời gian chụp và gửi ảnh kép (giây). */
  MISSION_CAPTURE_SECONDS("mission.capture_seconds", ParamValueType.INT, "120"),
  /** Gia hạn nhận ảnh (giây). */
  MISSION_UPLOAD_GRACE_SECONDS("mission.upload_grace_seconds", ParamValueType.INT, "10"),
  /** Số khuôn mặt tối thiểu trong ảnh kép. */
  MISSION_MIN_FACES("mission.min_faces", ParamValueType.INT, "2"),
  /** Điểm nhiệm vụ Dễ. */
  MISSION_POINTS_EASY("mission.points.easy", ParamValueType.INT, "1"),
  /** Điểm nhiệm vụ Vừa. */
  MISSION_POINTS_MEDIUM("mission.points.medium", ParamValueType.INT, "2"),
  /** Điểm nhiệm vụ Khó. */
  MISSION_POINTS_HARD("mission.points.hard", ParamValueType.INT, "3"),

  // --- Nhóm (APP-12 tới APP-16)
  /** Số thành viên tối đa mỗi nhóm. */
  GROUP_MAX_MEMBERS("group.max_members", ParamValueType.INT, "10"),
  /** Số thành viên tối thiểu để làm nhiệm vụ. */
  GROUP_MIN_MEMBERS_FOR_MISSION("group.min_members_for_mission", ParamValueType.INT, "2"),
  /** Số lần đổi nhóm mỗi tuần mỗi thành phố. */
  GROUP_SWITCH_PER_WEEK("group.switch_per_week", ParamValueType.INT, "1"),

  /** Số ngày yêu cầu vào nhóm chờ duyệt trước khi hết hạn (APP-16 BR-10). */
  GROUP_JOIN_REQUEST_EXPIRE_DAYS("group.join_request.expire_days", ParamValueType.INT, "14"),

  /** Số lần nhập sai mã nhóm tối đa trong cửa sổ (APP-14 BR-07). */
  GROUP_CODE_MAX_ATTEMPTS("group.code.max_attempts", ParamValueType.INT, "10"),
  /** Cửa sổ đếm và thời gian khóa nhập mã nhóm (phút). */
  GROUP_CODE_LOCK_MINUTES("group.code.lock_minutes", ParamValueType.INT, "10"),

  // --- Mùa chơi (ADM-19)
  /** Số tuần điền sẵn khi tạo mùa mới. */
  SEASON_DEFAULT_WEEKS("season.default_weeks", ParamValueType.INT, "12"),

  // --- Cộng đồng (APP-25, APP-29, APP-43)
  /** Số đề xuất nhiệm vụ tối đa mỗi tuần. */
  COMMUNITY_PROPOSALS_PER_WEEK("community.proposals_per_week", ParamValueType.INT, "3"),
  /** Số báo cáo APP-43 tối đa mỗi 24 giờ. */
  COMMUNITY_REPORTS_PER_24H("community.reports_per_24h", ParamValueType.INT, "5"),
  /** Số yêu cầu gỡ ảnh gửi từ trang web tối đa mỗi 24 giờ theo địa chỉ IP (ADM-24 BR-06). */
  COMMUNITY_WEB_PHOTO_REMOVAL_IP_PER_24H(
      "community.web_photo_removal_ip_per_24h", ParamValueType.INT, "20"),
  /** Số tem tối thiểu trong mùa để mở poster. */
  COMMUNITY_POSTER_MIN_STAMPS("community.poster_min_stamps", ParamValueType.INT, "2"),

  // --- Hệ thống (APP-47, NFR-06). QĐ-72: bỏ APP-01 nên không còn tham số màn hình chờ.
  /** Chu kỳ app gọi lại cấu hình khi đang mở (phút). */
  SYSTEM_CONFIG_REFRESH_MINUTES("system.config.refresh_minutes", ParamValueType.INT, "30"),
  /** Thời hạn lưu tọa độ check-in, nhật ký đăng nhập, nhật ký gửi OTP (ngày). */
  SYSTEM_DATA_RETENTION_DAYS("system.data_retention_days", ParamValueType.INT, "90"),
  /** Hạn xử lý yêu cầu bản sao dữ liệu cá nhân (ngày, ADM-24 BR-08). */
  SYSTEM_DATA_EXPORT_DUE_DAYS("system.data_export_due_days", ParamValueType.INT, "10"),
  /** Hạn của link tải bản sao dữ liệu cá nhân (ngày, ADM-24 BR-09). */
  SYSTEM_DATA_EXPORT_LINK_DAYS("system.data_export_link_days", ParamValueType.INT, "7"),
  /** Ngưỡng của tỷ lệ nhóm chơi đều (%, ADM-02 BR-01). */
  SYSTEM_GO_KILL_TARGET_PERCENT("system.go_kill_target_percent", ParamValueType.INT, "40"),
  /** Số thông báo thủ công tối đa mỗi người nhận trong 7 ngày (ADM-21 BR-03). */
  SYSTEM_MANUAL_PUSH_PER_WEEK("system.manual_push_per_week", ParamValueType.INT, "2"),

  // --- Bảo trì và phiên bản app (APP-47)
  /** Bật chế độ bảo trì. */
  APP_MAINTENANCE_ENABLED("app.maintenance.enabled", ParamValueType.BOOLEAN, "false"),
  /** Giờ kết thúc bảo trì dự kiến (ISO-8601). */
  APP_MAINTENANCE_END_AT("app.maintenance.end_at", ParamValueType.TIMESTAMP, ""),
  /** Phiên bản iOS tối thiểu bắt buộc. */
  APP_IOS_MIN_VERSION("app.ios.min_version", ParamValueType.STRING, "0.1.0"),
  /** Phiên bản iOS mới nhất. */
  APP_IOS_LATEST_VERSION("app.ios.latest_version", ParamValueType.STRING, "0.1.0"),
  /** Đường dẫn App Store. */
  APP_IOS_STORE_URL("app.ios.store_url", ParamValueType.STRING, ""),
  /** Phiên bản Android tối thiểu bắt buộc. */
  APP_ANDROID_MIN_VERSION("app.android.min_version", ParamValueType.STRING, "0.1.0"),
  /** Phiên bản Android mới nhất. */
  APP_ANDROID_LATEST_VERSION("app.android.latest_version", ParamValueType.STRING, "0.1.0"),
  /** Đường dẫn Google Play. */
  APP_ANDROID_STORE_URL("app.android.store_url", ParamValueType.STRING, ""),

  // --- Hệ thống (APP-01, APP-47, NFR-06)
  /** App quay lại màn hình trước mặt sau quá số phút này thì gọi lại cấu hình (APP-47 BR-08). */
  SYSTEM_CONFIG_RESUME_MINUTES("system.config.resume_minutes", ParamValueType.INT, "5");

  private static final Map<String, ParamKey> BY_KEY =
      Arrays.stream(values())
          .collect(Collectors.toUnmodifiableMap(ParamKey::key, Function.identity()));

  private final String key;
  private final ParamValueType type;
  private final String defaultValue;

  ParamKey(String key, ParamValueType type, String defaultValue) {
    this.key = key;
    this.type = type;
    this.defaultValue = defaultValue;
  }

  /** Khóa trong cột {@code system_parameter.param_key}. */
  public String key() {
    return key;
  }

  public ParamValueType type() {
    return type;
  }

  /** Giá trị mặc định theo SRS (ADM-22), dạng chuỗi như trong database. */
  public String defaultValue() {
    return defaultValue;
  }

  public static Optional<ParamKey> fromKey(String key) {
    return Optional.ofNullable(BY_KEY.get(key));
  }
}
