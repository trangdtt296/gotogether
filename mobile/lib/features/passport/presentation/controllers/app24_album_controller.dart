import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/passport/data/album_api.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/domain/album_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app24_album_controller.g.dart';

/// A1: mùa đang chọn của album một nhóm. null = mùa đang diễn ra.
@riverpod
class AlbumSeason extends _$AlbumSeason {
  @override
  int? build(int groupId) => null;

  // Notifier không có setter cho state nên giữ dạng phương thức.
  // ignore: use_setters_to_change_properties
  void show(int seasonId) => state = seasonId;
}

/// APP-24: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<AlbumData> app24Album(Ref ref, int groupId) async {
  final seasonId = ref.watch(albumSeasonProvider(groupId));
  final data = await guardApi(
    () => ref.watch(albumApiProvider).getAlbum(groupId, seasonId: seasonId),
  );
  ref.read(analyticsTrackerProvider).track('album_view', {'photoCount': data.photoCount});
  return data;
}

/// Ảnh thu nhỏ cho lưới (NFR riêng: tải ảnh nhỏ trước). Giữ trong bộ nhớ ít phút để cuộn lại
/// không phải tải lại.
@riverpod
Future<Uint8List> albumThumb(Ref ref, int groupId, int completionId) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 3), link.close);
  ref.onDispose(timer.cancel);
  final bytes = await guardApi(
    () => ref.watch(albumApiProvider).getPhoto(groupId, completionId, thumb: true),
  );
  return Uint8List.fromList(bytes);
}

enum AlbumDownloadStatus {
  idle,
  running,

  /// E1: mất mạng giữa chừng, còn phần chưa tải.
  interrupted,

  /// V-01: chưa có quyền lưu ảnh.
  denied,

  /// Lỗi khác (máy chủ, lưu ảnh).
  failed,

  /// A2: xong cả mùa.
  done,
}

class AlbumDownloadState {
  const AlbumDownloadState({
    this.status = AlbumDownloadStatus.idle,
    this.groupId,
    this.done = 0,
    this.total = 0,
  });

  final AlbumDownloadStatus status;
  final int? groupId;
  final int done;
  final int total;

  AlbumDownloadState copyWith({AlbumDownloadStatus? status, int? done}) => AlbumDownloadState(
    status: status ?? this.status,
    groupId: groupId,
    done: done ?? this.done,
    total: total,
  );
}

/// A2, E1: tải lần lượt toàn bộ ảnh của mùa vào thư viện. Giữ sống ngoài màn hình nên tiếp tục
/// khi người dùng sang màn khác hoặc app xuống nền (hệ điều hành còn cho chạy).
@Riverpod(keepAlive: true)
class AlbumDownload extends _$AlbumDownload {
  List<int> _pending = [];
  Color _logoColor = const Color(0xFFFFFFFF);

  @override
  AlbumDownloadState build() => const AlbumDownloadState();

  bool get isRunning => state.status == AlbumDownloadStatus.running;

  /// BR-03: ai cũng tải được; [completionIds] theo thứ tự hiển thị.
  Future<void> start(int groupId, List<int> completionIds, {required Color logoColor}) async {
    if (isRunning || completionIds.isEmpty) return;
    _pending = [...completionIds];
    _logoColor = logoColor;
    state = AlbumDownloadState(
      status: AlbumDownloadStatus.running,
      groupId: groupId,
      total: completionIds.length,
    );
    ref.read(analyticsTrackerProvider).track('album_download_all', {'count': completionIds.length});
    await _run();
  }

  /// E1: "Thử lại" tải tiếp phần còn lại.
  Future<void> resume() async {
    if (isRunning || _pending.isEmpty || state.groupId == null) return;
    state = state.copyWith(status: AlbumDownloadStatus.running);
    await _run();
  }

  /// Sau khi màn hình đã báo xong hoặc lỗi.
  void reset() {
    _pending = [];
    state = const AlbumDownloadState();
  }

  Future<void> _run() async {
    final groupId = state.groupId!;
    final api = ref.read(albumApiProvider);
    final saver = ref.read(photoSaverProvider);
    while (_pending.isNotEmpty) {
      final id = _pending.first;
      final SaveResult result;
      try {
        final bytes = await guardApi(() => api.getPhoto(groupId, id));
        result = await saver.save(Uint8List.fromList(bytes), logoColor: _logoColor);
      } on AppFailure catch (e) {
        if (!ref.mounted) return;
        state = state.copyWith(
          status: e.kind == FailureKind.network
              ? AlbumDownloadStatus.interrupted
              : AlbumDownloadStatus.failed,
        );
        return;
      }
      if (!ref.mounted) return;
      switch (result) {
        case SaveResult.saved:
          _pending.removeAt(0);
          state = state.copyWith(done: state.done + 1);
        case SaveResult.denied:
          state = state.copyWith(status: AlbumDownloadStatus.denied);
          return;
        case SaveResult.failed:
          state = state.copyWith(status: AlbumDownloadStatus.failed);
          return;
      }
    }
    state = state.copyWith(status: AlbumDownloadStatus.done);
  }
}

/// A4: ảnh gốc cho màn xem ảnh (ảnh không có tem), giữ trong bộ nhớ khi còn mở màn hình.
@riverpod
Future<Uint8List> albumPhoto(Ref ref, int groupId, int completionId) async {
  final bytes = await guardApi(() => ref.watch(albumApiProvider).getPhoto(groupId, completionId));
  return Uint8List.fromList(bytes);
}
