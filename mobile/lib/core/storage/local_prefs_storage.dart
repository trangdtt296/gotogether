import 'dart:math';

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
  static const _deviceIdKey = 'device_id';
  static const _onboardingDoneKey = 'onboarding_done';

  /// Cờ "đã xem giới thiệu" lưu trên máy.
  Future<bool> hasSeenOnboarding() async =>
      (await _storage.read(key: _seenOnboardingKey)) == 'true';

  Future<void> markOnboardingSeen() => _storage.write(key: _seenOnboardingKey, value: 'true');

  /// APP-06 mục 10, AC-04: cờ "đã hoàn tất luồng làm quen" (APP-05 → APP-06) lưu trên máy.
  Future<bool> isOnboardingDone() async => (await _storage.read(key: _onboardingDoneKey)) == 'true';

  Future<void> markOnboardingDone() => _storage.write(key: _onboardingDoneKey, value: 'true');

  /// Link đang chờ mở sau khi đăng nhập / tạo hồ sơ.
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

  /// NFR-02 mục (7): mã ngẫu nhiên của bản cài app, gửi kèm đăng nhập để giới hạn theo thiết bị
  /// (APP-03 BR-13).
  /// Không lấy từ phần cứng; gỡ app thì tạo mã mới.
  Future<String> readOrCreateDeviceId() async {
    final existing = await _storage.read(key: _deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _storage.write(key: _deviceIdKey, value: id);
    return id;
  }

  static const _homeCityKey = 'home_city_id';

  /// APP-07 BR-01, AC-04: thành phố người dùng tự chọn. Nhóm đang chọn suy ra từ thành phố.
  Future<int?> readHomeCityId() async => int.tryParse(await _storage.read(key: _homeCityKey) ?? '');

  Future<void> saveHomeCityId(int cityId) => _storage.write(key: _homeCityKey, value: '$cityId');

  Future<void> clearHomeCity() => _storage.delete(key: _homeCityKey);

  static const _designKey = 'design';

  /// NFR-02 mục (8), APP-42 BR-14: mã bộ giao diện đã chọn (tên trong `GtDesign`).
  Future<String?> readDesign() => _storage.read(key: _designKey);

  Future<void> saveDesign(String id) => _storage.write(key: _designKey, value: id);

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
