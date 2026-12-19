import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app29_propose_controller.freezed.dart';
part 'app29_propose_controller.g.dart';

/// BR-01
const proposalTitleMin = 5;
const proposalTitleMax = 60;
const proposalDescriptionMin = 20;
const proposalDescriptionMax = 300;

@freezed
abstract class App29State with _$App29State {
  const factory App29State({
    ProposalForm? form,

    /// E6: rỗng khi chưa tải được.
    @Default(<City>[]) List<City> cities,
    int? cityId,
    PlaceChoice? place,
    ProposalDifficulty? difficulty,

    /// BR-04: mặc định bật.
    @Default(true) bool showName,
    String? titleError,
    String? descriptionError,
    String? placeError,
    String? cityError,
    @Default(false) bool loading,
    @Default(false) bool isSubmitting,

    /// Người dùng đã đổi lựa chọn (thành phố, địa điểm, độ khó, hiện tên).
    @Default(false) bool touched,

    /// Đã gửi xong: cho thoát mà không hỏi.
    @Default(false) bool sent,
    ErrorBanner? banner,
  }) = _App29State;
}

/// Kết quả bấm nút gửi để màn hình xử lý tiếp.
enum ProposalSubmitResult { sent, invalid, limitReached, failed }

/// APP-29 Gửi đề xuất nhiệm vụ; [proposalId] khác null là sửa đề xuất "Cần bổ sung" (A1).
@riverpod
class App29Propose extends _$App29Propose {
  @override
  App29State build(int? proposalId) {
    unawaited(Future.microtask(load));
    return const App29State(loading: true);
  }

  ProposalsApi get _api => ref.read(proposalsApiProvider);

  Future<void> load() async {
    state = state.copyWith(banner: null, loading: true);
    try {
      final form = await guardApi(() => _api.getForm(proposalId: proposalId));
      if (!ref.mounted) return;
      final draft = form.draft;
      state = draft == null
          ? state.copyWith(form: form)
          : state.copyWith(
              form: form,
              cityId: draft.cityId,
              place: _placeOf(draft),
              difficulty: draft.difficulty,
              showName: draft.showName,
            );
      final cities = await guardApi(ref.read(profileApiProvider).listCities);
      final mainCityId = state.cityId ?? ref.read(viewedCityProvider) ?? await _mainCityId();
      if (!ref.mounted) return;
      final ids = cities.map((c) => c.id);
      // BR-08: mặc định thành phố đang xem ở APP-07
      state = state.copyWith(
        cities: cities,
        cityId: ids.contains(mainCityId) ? mainCityId : ids.firstOrNull,
        loading: false,
      );
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(banner: ErrorBanner.fromError(e), loading: false);
    }
  }

  Future<int?> _mainCityId() async {
    try {
      return (await guardApi(ref.read(profileApiProvider).getProfile)).mainCityId;
    } on AppFailure {
      return null;
    }
  }

  static PlaceChoice? _placeOf(ProposalDraft d) {
    if (d.free) return const PlaceChoice.free();
    final (latitude, longitude, address) = (d.latitude, d.longitude, d.address);
    if (latitude == null || longitude == null || address == null) return null;
    final comma = address.indexOf(', ');
    return PlaceChoice.pinned(
      name: comma < 0 ? address : address.substring(0, comma),
      address: comma < 0 ? address : address.substring(comma + 2),
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Địa điểm đã ghim thuộc thành phố cũ nên bỏ khi đổi thành phố.
  void selectCity(int cityId) {
    if (cityId == state.cityId) return;
    state = state.copyWith(
      cityId: cityId,
      cityError: null,
      place: state.place is PinnedPlaceChoice ? null : state.place,
      touched: true,
    );
  }

  void setPlace(PlaceChoice place) =>
      state = state.copyWith(place: place, placeError: null, touched: true);

  /// Bấm lại lựa chọn đang chọn thì bỏ (ô không bắt buộc).
  void toggleDifficulty(ProposalDifficulty value) =>
      state = state.copyWith(difficulty: state.difficulty == value ? null : value, touched: true);

  void setShowName({required bool value}) => state = state.copyWith(showName: value, touched: true);

  void onTitleChanged() {
    if (state.titleError != null) state = state.copyWith(titleError: null);
  }

  void onDescriptionChanged() {
    if (state.descriptionError != null) state = state.copyWith(descriptionError: null);
  }

  /// AC-02. Máy chủ kiểm tra lại toàn bộ, gồm từ cấm và trùng tên.
  Future<ProposalSubmitResult> submit(String rawTitle, String rawDescription) async {
    if (state.isSubmitting || state.form == null) return ProposalSubmitResult.failed;
    final title = rawTitle.trim().replaceAll(RegExp(r'\s+'), ' ');
    final description = rawDescription.trim();
    bool outside(String text, int min, int max) =>
        text.runes.length < min || text.runes.length > max;
    final cityId = state.cityId;
    final place = state.place;
    state = state.copyWith(
      titleError: outside(title, proposalTitleMin, proposalTitleMax)
          ? msgBody(MsgCode.MSG_29_01)
          : null,
      descriptionError: outside(description, proposalDescriptionMin, proposalDescriptionMax)
          ? msgBody(MsgCode.MSG_29_02)
          : null,
      placeError: place == null ? msgBody(MsgCode.MSG_29_03) : null,
    );
    if (state.titleError != null ||
        state.descriptionError != null ||
        place == null ||
        cityId == null) {
      return ProposalSubmitResult.invalid;
    }

    final pinned = place is PinnedPlaceChoice ? place : null;
    final body = SaveProposalRequest(
      title: title,
      description: description,
      cityId: cityId,
      free: pinned == null,
      showName: state.showName,
      latitude: pinned?.latitude,
      longitude: pinned?.longitude,
      address: pinned == null ? null : _fullAddress(pinned),
      difficulty: state.difficulty,
    );
    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final id = proposalId;
      await guardApi<void>(() => id == null ? _api.submit(body) : _api.resubmit(id, body));
      // Mục 12: proposal_submit
      ref.read(analyticsTrackerProvider).track('proposal_submit', {'free': pinned == null});
      if (ref.mounted) state = state.copyWith(sent: true);
      return ProposalSubmitResult.sent;
    } on AppFailure catch (f) {
      return ref.mounted ? _handleFailure(f) : ProposalSubmitResult.failed;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  static String _fullAddress(PinnedPlaceChoice p) =>
      p.address.startsWith(p.name) ? p.address : '${p.name}, ${p.address}';

  ProposalSubmitResult _handleFailure(AppFailure f) {
    // E2: giữ nguyên nội dung
    if (f.kind == FailureKind.network) {
      state = state.copyWith(banner: ErrorBanner.network);
      return ProposalSubmitResult.failed;
    }
    switch (f.msgCode) {
      case MsgCode.MSG_29_01:
      case MsgCode.MSG_29_10:
        state = state.copyWith(titleError: f.message);
      case MsgCode.MSG_29_02:
        state = state.copyWith(descriptionError: f.message);
      case MsgCode.MSG_29_11:
        state = f.params['field'] == 'description'
            ? state.copyWith(descriptionError: f.message)
            : state.copyWith(titleError: f.message);
      case MsgCode.MSG_29_03:
      case MsgCode.MSG_30_01:
        state = state.copyWith(placeError: f.message);
      case MsgCode.MSG_29_09:
        state = state.copyWith(cityError: f.message);
      case MsgCode.MSG_29_07:
        state = state.copyWith(form: state.form?.copyWith(limitReached: true));
        return ProposalSubmitResult.limitReached;
      default:
        // E3
        state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
        return ProposalSubmitResult.failed;
    }
    return ProposalSubmitResult.invalid;
  }
}
