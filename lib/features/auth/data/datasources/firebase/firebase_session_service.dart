import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/session_model.dart';

/// Enterprise Firebase Session Service.
/// Handles active sessions, multi-device tracking, and auto-logout mechanisms.
class FirebaseSessionService {
  final FirebaseFirestore _firestore;

  FirebaseSessionService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Uses a subcollection under the user document for strict security rules
  CollectionReference _sessionsRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('sessions');

  /// Create a new session tracking record
  Future<void> createSession({
    required String userId,
    required SessionModel session,
  }) async {
    await _sessionsRef(userId).doc(session.sessionId).set(session.toJson());
  }

  /// Mark session as ended (Logout / Auto Logout)
  Future<void> endSession({
    required String userId,
    required String sessionId,
  }) async {
    await _sessionsRef(userId).doc(sessionId).update({
      'sessionStatus': 'ended',
      'logoutTime': DateTime.now().toIso8601String(),
    });
  }

  /// Validate if the session is still active (Session Timeout Logic)
  Future<bool> isSessionValid({
    required String userId,
    required String sessionId,
    required int timeoutInHours,
  }) async {
    final doc = await _sessionsRef(userId).doc(sessionId).get();
    if (!doc.exists) return false;

    final sessionData = SessionModel.fromJson(doc.data() as Map<String, dynamic>);
    if (sessionData.sessionStatus != 'active') return false;

    // Check for session timeout
    final sessionAge = DateTime.now().difference(sessionData.loginTime).inHours;
    if (sessionAge >= timeoutInHours) {
      await endSession(userId: userId, sessionId: sessionId); // Auto Logout
      return false;
    }

    return true;
  }

  /// Get all active sessions (For Multi-Device Management Dashboard)
  Future<List<SessionModel>> getActiveSessions({required String userId}) async {
    final snapshot = await _sessionsRef(userId)
        .where('sessionStatus', isEqualTo: 'active')
        .get();

    return snapshot.docs
        .map((doc) => SessionModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  /// Kill all other active sessions except the current one (Remote Logout)
  Future<void> killOtherSessions({
    required String userId,
    required String currentSessionId,
  }) async {
    final activeSessions = await getActiveSessions(userId: userId);

    final batch = _firestore.batch();
    for (var session in activeSessions) {
      if (session.sessionId != currentSessionId) {
        final docRef = _sessionsRef(userId).doc(session.sessionId);
        batch.update(docRef, {
          'sessionStatus': 'terminated_remotely',
          'logoutTime': DateTime.now().toIso8601String(),
        });
      }
    }
    await batch.commit();
  }
}