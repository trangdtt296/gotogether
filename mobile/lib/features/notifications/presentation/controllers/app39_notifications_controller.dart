import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/notifications/data/notifications_api.dart';
import 'package:gotogether/features/notifications/domain/notification_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app39_notifications_controller.g.dart';

/// APP-39: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
class App39NotificationsController extends _$App39NotificationsController {
  bool _loadingMore = false;

  @override
  Future<NotificationList> build() => guardApi(ref.watch(notificationsApiProvider).list);

  /// Cuộn tới cuối thì lấy đoạn cũ hơn.
  Future<void> loadMore() async {
    final data = state.value;
    if (_loadingMore || data == null || !data.hasMore || data.items.isEmpty) return;
    _loadingMore = true;
    try {
      final api = ref.read(notificationsApiProvider);
      final next = await guardApi(() => api.list(before: data.items.last.id));
      final current = state.value;
      if (!ref.mounted || current == null) return;
      state = AsyncData(
        current.copyWith(items: [...current.items, ...next.items], hasMore: next.hasMore),
      );
    } on Object {
      // giữ phần đã tải; cuộn lại sẽ thử tiếp
    } finally {
      _loadingMore = false;
    }
  }

  /// AC-01
  Future<void> markRead(int id) async {
    final data = state.value;
    if (data == null) return;
    final item = data.items.where((n) => n.id == id).firstOrNull;
    // ADM-21: thông báo đội vận hành gửi vẫn báo máy chủ dù đã "Đọc hết", để đếm số người mở
    if (item == null || (item.read && item.title == null)) return;
    if (!item.read) {
      state = AsyncData(
        data.copyWith(
          items: [
            for (final n in data.items)
              if (n.id == id) n.copyWith(read: true) else n,
          ],
          unreadCount: data.unreadCount - 1,
        ),
      );
    }
    try {
      final api = ref.read(notificationsApiProvider);
      await guardApi(() => api.markRead(id));
    } on Object {
      // không chặn việc mở màn đích; lần tải sau lấy lại trạng thái thật
    }
  }

  /// AC-02, A1
  Future<void> markAllRead() async {
    final data = state.value;
    if (data == null) return;
    state = AsyncData(
      data.copyWith(items: [for (final n in data.items) n.copyWith(read: true)], unreadCount: 0),
    );
    try {
      final api = ref.read(notificationsApiProvider);
      await guardApi(api.markAllRead);
    } on Object {
      // lỗi mạng: tải lại để hiện đúng trạng thái và banner lỗi
      if (ref.mounted) ref.invalidateSelf();
    }
  }
}
