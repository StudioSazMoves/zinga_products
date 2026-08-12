// lib/features/notifications/presentation/controllers/notification_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';

// දැනුම්දීම් දත්ත රඳවා ගන්නා මොඩල් එක
class NotificationState {
  final int unreadCount;
  const NotificationState({this.unreadCount = 0});

  NotificationState copyWith({int? unreadCount}) {
    return NotificationState(unreadCount: unreadCount ?? this.unreadCount);
  }
}

// රිවර්පොඩ් ප්‍රොවයිඩර් එක
final notificationProvider = NotifierProvider<NotificationController, NotificationState>(() {
  return NotificationController();
});

class NotificationController extends Notifier<NotificationState> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  NotificationState build() {
    return const NotificationState();
  }

  // 🔴 අලුත් ඕඩර් එකක් හෝ Low Stock එකක් ආවම මේක කෝල් කරන්න
  Future<void> triggerAlert() async {
    // බැජ් කවුන්ට් එක එකකින් වැඩි කරනවා
    state = state.copyWith(unreadCount: state.unreadCount + 1);

    // සවුන්ඩ් එක ප්ලේ කරනවා
    try {
      // assets/sounds/alert.mp3 ලෙස ඔබේ ශබ්ද ගොනුව තිබිය යුතුය
      await _audioPlayer.play(AssetSource('sounds/alert.mp3'));
    } catch (e) {
      // ශබ්දය ප්ලේ වීමේ දෝෂ මඟහරවා ගැනීම
    }
  }

  // දැනුම්දීම් කියෙව්වට පස්සේ කවුන්ට් එක 0 කිරීම
  void clearNotifications() {
    state = state.copyWith(unreadCount: 0);
  }
}