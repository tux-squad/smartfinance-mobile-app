import 'package:equatable/equatable.dart';

import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';

/// Validated email address value object (max 100 characters).
final class EmailAddress extends Equatable {
  const EmailAddress._(this.value);

  final String value;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static Result<EmailAddress> create(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty || trimmed.length > 100 || !_emailRegex.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure(message: 'Please enter a valid email address.'),
      );
    }
    return Success(EmailAddress._(trimmed));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated password value object (8 to 100 characters).
final class Password extends Equatable {
  const Password._(this.value);

  final String value;

  static Result<Password> create(String raw) {
    if (raw.length < 8 || raw.length > 100) {
      return const Err(
        ValidationFailure(
          message: 'Password must be between 8 and 100 characters.',
        ),
      );
    }
    return Success(Password._(raw));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated 6-digit email OTP verification code.
final class OtpCode extends Equatable {
  const OtpCode._(this.value);

  final String value;

  static final _otpRegex = RegExp(r'^\d{6}$');

  static Result<OtpCode> create(String raw) {
    final trimmed = raw.trim();
    if (!_otpRegex.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure(message: 'Verification code must be 6 digits.'),
      );
    }
    return Success(OtpCode._(trimmed));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated 8-digit Peruvian DNI number.
final class DniNumber extends Equatable {
  const DniNumber._(this.value);

  final String value;

  static final _dniRegex = RegExp(r'^\d{8}$');

  static Result<DniNumber> create(String raw) {
    final trimmed = raw.trim();
    if (!_dniRegex.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure(message: 'DNI must contain exactly 8 digits.'),
      );
    }
    return Success(DniNumber._(trimmed));
  }

  @override
  List<Object?> get props => [value];
}
