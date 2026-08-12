// lib/core/widgets/notification_badge.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/notifications/presentation/controllers/notification_controller.dart';

class NotificationBadge extends ConsumerWidget {
  const NotificationBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // නොටිෆිකේෂන් කවුන්ට් එක ගන්නවා
    final notifState = ref.watch(notificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ප්‍රධාන සීනුව (Bell Icon)
        IconButton(
          icon: Icon(
            Icons.notifications_active_rounded,
            color: isDark ? Colors.tealAccent : Colors.teal.shade900,
            size: 30,
          ),
          onPressed: () {
            // ක්ලික් කළාම දැනුම්දීම් ටික 0 වෙනවා (පසුව මෙතනට Notification List එකක් දාන්න පුළුවන්)
            ref.read(notificationProvider.notifier).clearNotifications();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifications Cleared!')),
            );
          },
        ),

        // රතු පාට බැජ් එක (Count > 0 නම් පමණක් පෙන්වයි)
        if (notifState.unreadCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.redAccent.shade700,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF121212) : Colors.white,
                  width: 2,
                ),
              ),
              constraints: const BoxConstraints(
                minWidth: 22,
                minHeight: 22,
              ),
              child: Center(
                child: Text(
                  '${notifState.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}