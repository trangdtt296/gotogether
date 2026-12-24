import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/notifications/data/weekly_reminders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_repository.g.dart';

/// Một chỗ duy nhất bắt đầu / kết thúc phiên đăng nhập trên máy. Màn hình và controller không
/// đọc / ghi [TokenStorage] trực tiếp (trừ `AuthInterceptor` làm mới token).
class SessionRepository {
  SessionRepository(this._tokens, {this.onStarted, this.onCleared});

  final TokenStorage _tokens;

  /// Gọi sau khi lưu phiên mới.
  final void Function()? onStarted;

  /// Gọi sau khi đăng xuất, để xóa lựa chọn gắn với tài khoản (APP-07 BR-01).
  final Future<void> Function()? onCleared;

  /// Lưu phiên sau khi đăng nhập (APP-03 BR-09) hoặc đăng ký xong (APP-52 bước 7).
  Future<void> start({required String accessToken, required String refreshToken}) async {
    await _tokens.save(access: accessToken, refresh: refreshToken);
    onStarted?.call();
  }

  /// Máy đang giữ phiên (còn refresh token); phiên có còn hiệu lực hay không do máy chủ quyết định.
  Future<bool> hasSession() async => await _tokens.readRefreshToken() != null;

  /// Xóa phiên trên máy (đăng xuất ở APP-42 gọi API hủy phiên trước, xem App42SettingsController).
  Future<void> clear() async {
    await _tokens.clear();
    await onCleared?.call();
  }
}

@Riverpod(keepAlive: true)
SessionRepository sessionRepository(Ref ref) => SessionRepository(
  ref.watch(tokenStorageProvider),
  onStarted: () => ref.read(sessionStartedProvider.notifier).started(),
  onCleared: () async {
    await ref.read(localPrefsStorageProvider).clearHomeCity();
    // APP-39 AT-20: đăng xuất / xóa tài khoản thì hủy nhắc tuần của tài khoản cũ
    await ref.read(weeklyRemindersProvider).clear();
  },
);

/// Tín hiệu vừa bắt đầu phiên đăng nhập (đăng nhập, đăng ký xong, đổi mật khẩu): `GoTogetherApp`
/// nghe để đăng ký nhận thông báo đẩy cho máy này. Giá trị là số lần, chỉ để báo thay đổi.
@Riverpod(keepAlive: true)
class SessionStarted extends _$SessionStarted {
  @override
  int build() => 0;

  void started() => state++;
}

/// Tín hiệu phiên hết hạn / bị hủy: `AuthInterceptor` làm mới token bị máy chủ từ chối thì gọi
/// [expired]; `GoTogetherApp` nghe và đưa người dùng về APP-03 kèm toast MSG-01-04 (APP-07 BR-14).
/// Giá trị là số lần đã hết hạn, chỉ để báo thay đổi.
@Riverpod(keepAlive: true)
class SessionExpiry extends _$SessionExpiry {
  @override
  int build() => 0;

  /// Lần gần nhất là do admin khóa tài khoản: APP-03 hiện popup MSG-01-05 (ADM-16 AT-02).
  bool accountLocked = false;

  void expired({bool accountLocked = false}) {
    this.accountLocked = accountLocked;
    state++;
  }
}
