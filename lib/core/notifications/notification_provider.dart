import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'notification_model.dart';
import 'notification_service.dart';

/// Exposes the NotificationService to the application
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Manages the state of notifications securely and exposes AsyncValue to the UI
final notificationProvider = StateNotifierProvider<NotificationNotifier, AsyncValue<List<NotificationModel>>>((ref) {
  final service = ref.watch(notificationServiceProvider);
  return NotificationNotifier(service);
});

class NotificationNotifier extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  final NotificationService _service;

  NotificationNotifier(this._service) : super(const AsyncValue.loading()) {
    fetchNotifications();
  }

  /// Fetches notifications from the backend
  Future<void> fetchNotifications() async {
    state = const AsyncValue.loading();
    try {
      final notifications = await _service.getNotifications();
      state = AsyncValue.data(notifications);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Marks a specific notification as read by ID
  void markAsRead(String id) {
    state = state.whenData((notifications) {
      return notifications.map((notification) {
        if (notification.id == id) {
          return notification.copyWith(isRead: true);
        }
        return notification;
      }).toList();
    });
  }

  /// Marks all notifications as read instantly
  void markAllAsRead() {
    state = state.whenData((notifications) {
      return notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
  }

  /// Helper getter to quickly find the number of unread notifications (e.g., for badges)
  int get unreadCount {
    return state.maybeWhen(
      data: (notifications) => notifications.where((n) => !n.isRead).length,
      orElse: () => 0,
    );
  }
}