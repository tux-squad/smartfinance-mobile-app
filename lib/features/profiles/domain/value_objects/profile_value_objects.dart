import 'package:equatable/equatable.dart';

import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';

/// Validated national identifier (8 to 20 alphanumeric characters).
final class NationalId extends Equatable {
  const NationalId._(this.value);

  final String value;

  static final _pattern = RegExp(r'^[0-9A-Za-z]{8,20}$');

  static Result<NationalId> create(String raw) {
    final trimmed = raw.trim();
    if (!_pattern.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure(
          message: 'National ID must be 8 to 20 alphanumeric characters.',
        ),
      );
    }
    return Success(NationalId._(trimmed));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated monthly income monetary value.
final class MonthlyIncome extends Equatable {
  const MonthlyIncome._({required this.amount, required this.currency});

  final double amount;
  final String currency;

  static Result<MonthlyIncome> create({
    required double amount,
    required String currency,
  }) {
    if (amount < 0) {
      return const Err(
        ValidationFailure(message: 'Monthly income cannot be negative.'),
      );
    }
    final normalizedCurrency = currency.trim().toUpperCase();
    if (normalizedCurrency.length != 3) {
      return const Err(
        ValidationFailure(message: 'Currency must be a 3-letter ISO code.'),
      );
    }
    return Success(
      MonthlyIncome._(amount: amount, currency: normalizedCurrency),
    );
  }

  @override
  List<Object?> get props => [amount, currency];
}

/// Validated phone country code and mobile number.
final class PhoneContact extends Equatable {
  const PhoneContact._({required this.countryCode, required this.mobilePhone});

  final String countryCode;
  final String mobilePhone;

  static Result<PhoneContact> create({
    required String countryCode,
    required String mobilePhone,
  }) {
    final code = countryCode.trim();
    final phone = mobilePhone.trim();
    if (code.isEmpty || code.length > 5) {
      return const Err(
        ValidationFailure(
          message: 'Phone country code must be 1 to 5 characters.',
        ),
      );
    }
    if (phone.isEmpty || phone.length > 15) {
      return const Err(
        ValidationFailure(
          message: 'Mobile phone must be 1 to 15 characters.',
        ),
      );
    }
    return Success(PhoneContact._(countryCode: code, mobilePhone: phone));
  }

  @override
  List<Object?> get props => [countryCode, mobilePhone];
}
