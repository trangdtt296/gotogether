import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'viewed_city.g.dart';

/// Thành phố đang xem ở Trang chủ (APP-07 BR-01), cho màn khác chọn sẵn (APP-12).
@Riverpod(keepAlive: true)
class ViewedCity extends _$ViewedCity {
  @override
  int? build() => null;

  // Gán từ Trang chủ; dùng hàm cho rõ ý thay vì setter.
  // ignore: use_setters_to_change_properties
  void set(int cityId) => state = cityId;
}
