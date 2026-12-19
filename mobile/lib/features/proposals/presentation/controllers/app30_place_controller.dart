import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/proposals/data/places_api.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app30_place_controller.freezed.dart';
part 'app30_place_controller.g.dart';

/// Chờ người dùng ngừng kéo / ngừng gõ rồi mới gọi dịch vụ bản đồ (có hạn mức).
const _debounce = Duration(milliseconds: 500);
const _queryMin = 3;

@freezed
abstract class App30State with _$App30State {
  const factory App30State({
    /// A1
    @Default(false) bool free,

    /// Tọa độ dưới ghim; null khi bản đồ chưa sẵn sàng.
    ({double latitude, double longitude})? point,

    /// Thông tin điểm ghim; null khi đang tải.
    PlacePin? pin,

    /// Kết quả tìm; null khi không tìm.
    List<Place>? results,
    @Default(false) bool usedSearch,
    ErrorBanner? banner,
  }) = _App30State;
}

@riverpod
Future<PlaceArea> app30Area(Ref ref, int cityId) =>
    guardApi(() => ref.watch(placesApiProvider).getArea(cityId));

/// APP-30: điểm ghim và tìm kiếm trong thành phố [cityId].
@riverpod
class App30Place extends _$App30Place {
  Timer? _pinTimer;
  Timer? _searchTimer;
  int _pinRequest = 0;
  int _searchRequest = 0;
  Future<void> Function()? _failed;

  @override
  App30State build(int cityId) {
    ref.onDispose(() {
      _pinTimer?.cancel();
      _searchTimer?.cancel();
    });
    return const App30State();
  }

  /// Mở lại từ APP-29 với lựa chọn đã có.
  void restore(PlaceChoice choice) {
    switch (choice) {
      case FreePlaceChoice():
        state = state.copyWith(free: true);
      case PinnedPlaceChoice(:final name, :final address, :final latitude, :final longitude):
        _set((latitude: latitude, longitude: longitude), name, address);
    }
  }

  void setFree({required bool value}) => state = state.copyWith(free: value);

  /// AC-01
  void movePin(double latitude, double longitude) {
    final request = ++_pinRequest;
    state = state.copyWith(point: (latitude: latitude, longitude: longitude), pin: null);
    _pinTimer?.cancel();
    _pinTimer = Timer(_debounce, () => unawaited(_loadPin(request)));
  }

  Future<void> _loadPin(int request) async {
    final point = state.point;
    if (point == null) return;
    try {
      final pin = await guardApi(
        () => ref.read(placesApiProvider).getPin(cityId, point.latitude, point.longitude),
      );
      if (!ref.mounted || request != _pinRequest) return;
      state = state.copyWith(pin: pin, banner: null);
    } on Object catch (e) {
      // E2, E3
      if (!ref.mounted || request != _pinRequest) return;
      _fail(e, () => _loadPin(request));
    }
  }

  void search(String text) {
    final query = text.trim();
    final request = ++_searchRequest;
    _searchTimer?.cancel();
    if (query.length < _queryMin) {
      state = state.copyWith(results: null);
      return;
    }
    _searchTimer = Timer(_debounce, () => unawaited(_search(request, query)));
  }

  Future<void> _search(int request, String query) async {
    try {
      final list = await guardApi(() => ref.read(placesApiProvider).search(cityId, query));
      if (!ref.mounted || request != _searchRequest) return;
      state = state.copyWith(results: list.places, banner: null);
    } on Object catch (e) {
      if (!ref.mounted || request != _searchRequest) return;
      _fail(e, () => _search(request, query));
    }
  }

  /// AC-02: trả tọa độ để màn hình chuyển bản đồ; null khi không lấy được.
  Future<({double latitude, double longitude})?> select(Place place) async {
    _searchRequest++;
    state = state.copyWith(results: null);
    try {
      var chosen = place;
      if (chosen.latitude == null) {
        chosen = await guardApi(() => ref.read(placesApiProvider).getDetail(place.id));
      }
      final latitude = chosen.latitude;
      final longitude = chosen.longitude;
      if (!ref.mounted || latitude == null || longitude == null) return null;
      final point = (latitude: latitude, longitude: longitude);
      // Vẫn hỏi máy chủ xem điểm có trong thành phố không (V-01), nhưng giữ tên đã chọn
      final pin = await guardApi(
        () => ref.read(placesApiProvider).getPin(cityId, latitude, longitude),
      );
      if (!ref.mounted) return null;
      _set(point, chosen.name, chosen.address, insideCity: pin.insideCity);
      return point;
    } on Object catch (e) {
      if (ref.mounted) _fail(e, () async => await select(place));
      return null;
    }
  }

  void _set(
    ({double latitude, double longitude}) point,
    String name,
    String address, {
    bool insideCity = true,
  }) {
    _pinRequest++;
    _pinTimer?.cancel();
    state = state.copyWith(
      point: point,
      pin: PlacePin(insideCity: insideCity, name: name, address: address),
      usedSearch: true,
      banner: null,
    );
  }

  void _fail(Object error, Future<void> Function() again) {
    _failed = again;
    state = state.copyWith(banner: ErrorBanner.fromError(error));
  }

  /// Nút "Thử lại" trên banner: gọi lại đúng lệnh vừa thất bại.
  Future<void> retry() async {
    final again = _failed;
    state = state.copyWith(banner: null);
    await again?.call();
  }

  /// AC-03; mục 12: place_pick.
  PlaceChoice? confirm() {
    final point = state.point;
    final pin = state.pin;
    final PlaceChoice choice;
    if (state.free) {
      choice = const PlaceChoice.free();
    } else if (point != null && pin != null && pin.insideCity) {
      final coordinates =
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      choice = PlaceChoice.pinned(
        name: pin.name ?? 'Điểm đã ghim',
        address: pin.address ?? coordinates,
        latitude: point.latitude,
        longitude: point.longitude,
      );
    } else {
      return null;
    }
    ref.read(analyticsTrackerProvider).track('place_pick', {
      'free': state.free,
      'usedSearch': state.usedSearch,
    });
    return choice;
  }
}
