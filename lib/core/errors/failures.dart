/// Failure classes for clean error handling in the domain layer.
abstract class Failure {
  final String message;
  const Failure({required this.message});

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class LocationFailure extends Failure {
  const LocationFailure({required super.message});
}

class PaymentFailure extends Failure {
  const PaymentFailure({required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
  });
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}
