import 'package:equatable/equatable.dart';

/// Base type for every expected error that crosses a layer boundary.
///
/// Failures describe *what* went wrong; the presentation layer decides
/// how to word it for the user (in the user's language).
sealed class Failure extends Equatable {
  const Failure([this.details]);

  /// Technical details for logs. Never shown to the user as-is.
  final String? details;

  @override
  List<Object?> get props => [details];
}

/// The requested record does not exist (unknown QR code, deleted member...).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.details]);
}

/// The input breaks a business rule (missing name, invalid phone...).
final class ValidationFailure extends Failure {
  const ValidationFailure(this.reason, [super.details]);

  final ValidationReason reason;

  @override
  List<Object?> get props => [reason, details];
}

enum ValidationReason {
  nameRequired,
  phoneInvalid,
  hoursInvalid,
  priceInvalid,
  durationInvalid,
  weekdaysEmpty,
  emailInvalid,
  passwordShort,
  emailTaken,
  genderRequired,
  visitsInvalid,
  firstVisitUsed,
  memberNumberInvalid,
}

/// Signing in did not work; [reason] says why, for the login screen.
final class AuthFailure extends Failure {
  const AuthFailure(this.reason, [super.details]);

  final AuthFailureReason reason;

  @override
  List<Object?> get props => [reason, details];
}

enum AuthFailureReason { invalidCredentials, notAdmin, schemaMissing, network }

/// A member with this phone number already exists: one member per number.
final class MemberExistsFailure extends Failure {
  const MemberExistsFailure({required this.name, required this.number, String? details}) : super(details);

  /// The existing member, to tell the admin who it is.
  final String name;
  final int number;

  @override
  List<Object?> get props => [name, number, details];
}

/// The data source could not be reached or refused the operation.
final class StorageFailure extends Failure {
  const StorageFailure([super.details]);
}

/// Anything we did not anticipate.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.details]);
}
