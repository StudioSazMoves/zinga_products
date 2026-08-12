import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Firebase Security Service.
/// Handles Brute-force protection, Account Locks, and Email Verification.
class FirebaseSecurityService {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseSecurityService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _securityRef => _firestore.collection('security_logs');

  /// Send Email Verification
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Check if Email is Verified
  bool isEmailVerified() {
    final user = _firebaseAuth.currentUser;
    user?.reload(); // Force reload to get the latest status
    return user?.emailVerified ?? false;
  }

  /// Record a failed login attempt (Brute-force protection tracking)
  Future<void> recordFailedLogin({required String email}) async {
    final docRef = _securityRef.doc(email);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        transaction.set(docRef, {
          'failedAttempts': 1,
          'lastFailedAt': FieldValue.serverTimestamp(),
          'lockedUntil': null,
        });
        return;
      }

      final data = snapshot.data() as Map<String, dynamic>;
      int currentAttempts = (data['failedAttempts'] as int?) ?? 0;
      int newAttempts = currentAttempts + 1;

      // Enterprise Policy: Lock account for 15 mins after 5 failed attempts
      if (newAttempts >= 5) {
        final lockTime = DateTime.now().add(const Duration(minutes: 15));
        transaction.update(docRef, {
          'failedAttempts': newAttempts,
          'lastFailedAt': FieldValue.serverTimestamp(),
          'lockedUntil': lockTime.toIso8601String(),
        });
      } else {
        transaction.update(docRef, {
          'failedAttempts': newAttempts,
          'lastFailedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  /// Check if the account is currently locked out
  Future<bool> isAccountLocked({required String email}) async {
    final docRef = await _securityRef.doc(email).get();
    if (!docRef.exists) return false;

    final data = docRef.data() as Map<String, dynamic>;
    final lockedUntilStr = data['lockedUntil'] as String?;

    if (lockedUntilStr != null) {
      final lockedUntil = DateTime.parse(lockedUntilStr);
      if (DateTime.now().isBefore(lockedUntil)) {
        return true; // Account is still locked
      } else {
        await resetFailedAttempts(email: email);
      }
    }
    return false;
  }

  /// Reset failed attempts upon successful login
  Future<void> resetFailedAttempts({required String email}) async {
    final docRef = _securityRef.doc(email);
    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.update({
        'failedAttempts': 0,
        'lockedUntil': null,
      });
    }
  }
}