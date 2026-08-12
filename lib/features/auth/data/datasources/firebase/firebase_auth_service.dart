import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Enterprise Standard Google Login (Bypassing external packages)
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 100% Firebase Native Approach (Works on Android, iOS & Web natively)
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      return await _firebaseAuth.signInWithProvider(googleProvider);
    } catch (e) {
      // User canceled or login failed
      return null;
    }
  }

  Future<void> signInWithPhone({required String phoneNumber}) async {
    throw UnimplementedError('Phone authentication is future-ready but not yet activated.');
  }

  Future<void> signOut() async {
    // Only need to sign out from Firebase now!
    await _firebaseAuth.signOut();
  }

  User? get currentUser => _firebaseAuth.currentUser;
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
}