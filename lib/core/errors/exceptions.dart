/// Custom exceptions for ParkEase.
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException({required this.message, this.statusCode});

  @override
  String toString() => 'ServerException: $message (code: $statusCode)';
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

class AuthException implements Exception {
  final String message;
  final String? code;
  const AuthException({required this.message, this.code});

  @override
  String toString() => 'AuthException: $message (code: $code)';

  /// Maps Firebase Auth error codes to user-friendly messages.
  factory AuthException.fromFirebaseCode(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthException(
          message: 'No account found with this email',
          code: 'user-not-found',
        );
      case 'wrong-password':
        return const AuthException(
          message: 'Incorrect password. Please try again',
          code: 'wrong-password',
        );
      case 'email-already-in-use':
        return const AuthException(
          message: 'An account already exists with this email',
          code: 'email-already-in-use',
        );
      case 'weak-password':
        return const AuthException(
          message: 'Password is too weak. Use at least 8 characters',
          code: 'weak-password',
        );
      case 'invalid-email':
        return const AuthException(
          message: 'Please enter a valid email address',
          code: 'invalid-email',
        );
      case 'too-many-requests':
        return const AuthException(
          message: 'Too many attempts. Please try again later',
          code: 'too-many-requests',
        );
      case 'network-request-failed':
        return const AuthException(
          message: 'Network error. Please check your internet connection',
          code: 'network-request-failed',
        );
      default:
        return AuthException(
          message: 'Authentication failed. Please try again',
          code: code,
        );
    }
  }
}

class LocationException implements Exception {
  final String message;
  const LocationException({required this.message});

  @override
  String toString() => 'LocationException: $message';
}

class PaymentException implements Exception {
  final String message;
  final String? paymentId;
  const PaymentException({required this.message, this.paymentId});

  @override
  String toString() => 'PaymentException: $message';
}
