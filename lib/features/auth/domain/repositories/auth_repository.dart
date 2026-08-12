import '../../data/models/user_model.dart';
import '../../data/models/user_role_model.dart';
import '../../data/models/session_model.dart';
import '../../data/models/login_response_model.dart';

/// Abstract repository defining Enterprise Authentication & Security contracts.
abstract class AuthRepository {
  // ==========================================
  // CORE AUTHENTICATION FEATURES
  // ==========================================

  Future<LoginResponseModel> login({
    required String email,
    required String password,
    required String deviceInfo,
  });

  Future<void> logout();

  Future<UserModel> registerUser({
    required UserModel user,
    required String password,
  });

  Future<UserModel?> getCurrentUser();

  Future<bool> checkAuthStatus();

  Future<UserModel> updateUserProfile({required UserModel user});

  // ==========================================
  // ACCOUNT & PASSWORD MANAGEMENT
  // ==========================================

  Future<void> resetPassword({required String email});

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<void> deleteUserAccount({required String userId});

  // ==========================================
  // ENTERPRISE SECURITY & SESSION FEATURES
  // ==========================================

  Future<SessionModel> validateSession({required String sessionId});

  Future<void> autoLogout({required String reason});

  Future<bool> validateRole({
    required UserRole currentRole,
    required List<UserRole> allowedRoles,
  });

  Future<void> verifyAccount({required String verificationCode});

  Future<void> sendEmailVerification({required String email});

  Future<bool> validatePasswordStrength({required String password});
}