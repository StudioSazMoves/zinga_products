import 'notification_model.dart';

/// Enterprise Notification Service
/// Simulates fetching and managing notifications from a remote backend.
class NotificationService {

  /// Fetches the latest notifications for the current user.
  Future<List<NotificationModel>> getNotifications() async {
    // Simulate network delay for realistic UI loading states
    await Future.delayed(const Duration(milliseconds: 800));

    // Dummy Enterprise Data covering all requested notification types
    return [
      NotificationModel(
        id: '1',
        title: 'Critical: Low Stock Alert',
        message: 'Premium Widgets inventory has dropped below the 50 units threshold.',
        type: NotificationType.inventory,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      NotificationModel(
        id: '2',
        title: 'New Enterprise Order #ORD-9921',
        message: 'Tech Solutions Ltd placed a new bulk order for Rs. 450,000.',
        type: NotificationType.order,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: true, // Already read
      ),
      NotificationModel(
        id: '3',
        title: 'System Maintenance Scheduled',
        message: 'ERP system will be down for routine maintenance on Sunday 2:00 AM.',
        type: NotificationType.system,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      NotificationModel(
        id: '4',
        title: 'Monthly Financial Report',
        message: 'The consolidated finance report for July 2026 is ready for review.',
        type: NotificationType.finance,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: '5',
        title: 'Admin Access Granted',
        message: 'User Nimal Silva has been granted Warehouse Admin privileges.',
        type: NotificationType.admin,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
      NotificationModel(
        id: '6',
        title: 'Welcome to Zinga ERP',
        message: 'Please complete your user profile settings and preferences.',
        type: NotificationType.user,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        isRead: true,
      ),
    ];
  }
}