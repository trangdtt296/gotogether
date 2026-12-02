import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'local_prefs_storage.g.dart';

/// Lưu các cờ cục bộ được phép theo danh sách NFR-02 (QĐ-15, GT-058).
/// Không dùng để lưu dữ liệu nghiệp vụ.
class LocalPrefsStorage {
  LocalPrefsStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _seenOnboardingKey = 'has_seen_onboarding';
  static const _pendingDeepLinkKey = 'pending_deep_link';
  static const _dismissedVersionKey = 'dismissed_update_version';
  static const _dismissedAtKey = 'dismissed_update_at';

  /// APP-01 BR-06: cờ "đã xem giới thiệu" lưu trên máy.
  Future<bool> hasSeenOnboarding() async =>
      (await _storage.read(key: _seenOnboardingKey)) == 'true';

  Future<void> markOnboardingSeen() => _storage.write(key: _seenOnboardingKey, value: 'true');

  /// APP-01 luồng A1: link đang chờ mở sau khi đăng nhập / tạo hồ sơ.
  Future<String?> readPendingDeepLink() => _storage.read(key: _pendingDeepLinkKey);

  Future<void> savePendingDeepLink(String link) =>
      _storage.write(key: _pendingDeepLinkKey, value: link);

  Future<String?> consumePendingDeepLink() async {
    final link = await _storage.read(key: _pendingDeepLinkKey);
    if (link != null) {
      await _storage.delete(key: _pendingDeepLinkKey);
    }
    return link;
  }

  /// APP-47 BR-06: mốc hoãn gợi ý cập nhật theo số phiên bản (7 ngày).
  Future<({String version, DateTime dismissedAt})?> readDismissedUpdate() async {
    final version = await _storage.read(key: _dismissedVersionKey);
    final rawAt = await _storage.read(key: _dismissedAtKey);
    if (version == null || rawAt == null) return null;
    final parsed = DateTime.tryParse(rawAt);
    if (parsed == null) return null;
    return (version: version, dismissedAt: parsed);
  }

  Future<void> saveDismissedUpdate(String version, DateTime at) async {
    await _storage.write(key: _dismissedVersionKey, value: version);
    await _storage.write(key: _dismissedAtKey, value: at.toUtc().toIso8601String());
  }
}

@Riverpod(keepAlive: true)
LocalPrefsStorage localPrefsStorage(Ref ref) => LocalPrefsStorage(const FlutterSecureStorage());
