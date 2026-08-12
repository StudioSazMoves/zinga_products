import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

/// Enterprise Firebase User Service.
/// Manages user profile data inside Firestore (CRUD operations).
class FirebaseUserService {
  final FirebaseFirestore _firestore;

  FirebaseUserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore.collection('users');

  /// Create a new user profile document in Firestore
  Future<void> createUserProfile({required UserModel user}) async {
    await _usersRef.doc(user.userId).set(
      user.toJson(),
      SetOptions(merge: true),
    );
  }

  /// Fetch user profile by User ID
  Future<UserModel?> getUserProfile({required String userId}) async {
    final docSnapshot = await _usersRef.doc(userId).get();

    if (docSnapshot.exists && docSnapshot.data() != null) {
      return UserModel.fromJson(docSnapshot.data() as Map<String, dynamic>);
    }
    return null;
  }

  /// Update existing user profile
  Future<void> updateUserProfile({required UserModel user}) async {
    await _usersRef.doc(user.userId).update(user.toJson());
  }

  /// Soft Delete or Hard Delete user profile based on enterprise policy
  Future<void> deleteUserProfile({required String userId}) async {
    // Enterprise Standard: Soft delete by changing status
    await _usersRef.doc(userId).update({
      'accountStatus': 'deleted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update last login timestamp and increment login count
  Future<void> updateLoginMetrics({required String userId}) async {
    await _usersRef.doc(userId).update({
      'lastLoginDate': DateTime.now().toIso8601String(),
      'loginCount': FieldValue.increment(1),
    });
  }
}