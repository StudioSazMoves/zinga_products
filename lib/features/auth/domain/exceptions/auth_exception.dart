/// Enterprise Custom Exception for Authentication Flow.
/// Handles all Auth and Security related errors securely.
class AuthException implements Exception {
  final String message;
  final String code;
  final StackTrace? stackTrace;

  const AuthException({
    required this.message,
    required this.code,
    this.stackTrace,
  });

  // Pre-defined security & auth exceptions
  factory AuthException.invalidCredentials() => const AuthException(
    message: 'Invalid email or password.',
    code: 'INVALID_CREDENTIALS',
  );

  factory AuthException.sessionExpired() => const AuthException(
    message: 'Your session has expired. Please log in again.',
    code: 'SESSION_EXPIRED',
  );

  factory AuthException.unauthorizedRole() => const AuthException(
    message: 'You do not have permission to perform this action.',
    code: 'UNAUTHORIZED_ROLE',
  );

  factory AuthException.accountLocked() => const AuthException(
    message: 'Your account has been locked due to multiple failed attempts.',
    code: 'ACCOUNT_LOCKED',
  );

  factory AuthException.unverifiedEmail() => const AuthException(
    message: 'Please verify your email address before proceeding.',
    code: 'UNVERIFIED_EMAIL',
  );

  factory AuthException.weakPassword() => const AuthException(
    message: 'Password does not meet enterprise security requirements.',
    code: 'WEAK_PASSWORD',
  );

  factory AuthException.networkError() => const AuthException(
    message: 'Network connection failed. Please try again.',
    code: 'NETWORK_ERROR',
  );

  factory AuthException.unknown([String? details]) => AuthException(
    message: details ?? 'An unknown authentication error occurred.',
    code: 'UNKNOWN_ERROR',
  );

  @override
  String toString() => 'AuthException: $message (Code: $code)';
}