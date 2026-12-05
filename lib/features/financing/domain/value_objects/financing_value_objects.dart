import 'package:equatable/equatable.dart';

import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';

/// Validated loan term in months.
final class LoanTermMonths extends Equatable {
  const LoanTermMonths._(this.value);

  final int value;

  static Result<LoanTermMonths> create(int months, {int maxMonths = 360}) {
    if (months < 1 || months > maxMonths) {
      return Err(
        ValidationFailure(
          message: 'Loan term must be between 1 and $maxMonths months.',
        ),
      );
    }
    return Success(LoanTermMonths._(months));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated annual effective interest rate (TEA) percentage (0.00 - 100.00).
final class TeaRate extends Equatable {
  const TeaRate._(this.value);

  final double value;

  static Result<TeaRate> create(double rate) {
    if (rate < 0 || rate > 100) {
      return const Err(
        ValidationFailure(
          message: 'Annual effective rate must be between 0 and 100%.',
        ),
      );
    }
    return Success(TeaRate._(rate));
  }

  @override
  List<Object?> get props => [value];
}

/// Validated down payment percentage.
final class DownPaymentPercentage extends Equatable {
  const DownPaymentPercentage._(this.value);

  final double value;

  static Result<DownPaymentPercentage> create(
    double percentage, {
    double maxPercentage = 100,
  }) {
    if (percentage < 0 || percentage > maxPercentage) {
      return Err(
        ValidationFailure(
          message:
              'Down payment percentage must be between 0 and $maxPercentage%.',
        ),
      );
    }
    return Success(DownPaymentPercentage._(percentage));
  }

  @override
  List<Object?> get props => [value];
}
