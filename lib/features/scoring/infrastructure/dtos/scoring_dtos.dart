import '../../domain/entities/scoring_entities.dart';

/// DTO for `PreEvaluationResource`.
class PreEvaluationDto {
  const PreEvaluationDto({
    required this.preloadedFromProfile,
    required this.currency,
    required this.monthlyIncome,
    required this.monthlyDebts,
    required this.recommendedInstallment,
    required this.maxBorrowingCapacity,
    required this.dtiRatio,
    required this.numericScore,
    required this.riskTier,
    required this.overIndebted,
    this.nationalId,
  });

  final bool preloadedFromProfile;
  final String? nationalId;
  final String currency;
  final double monthlyIncome;
  final double monthlyDebts;
  final double recommendedInstallment;
  final double maxBorrowingCapacity;
  final double dtiRatio;
  final int numericScore;
  final String riskTier;
  final bool overIndebted;

  factory PreEvaluationDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'preloadedFromProfile': bool preloadedFromProfile,
        'currency': String currency,
        'monthlyIncome': num monthlyIncome,
        'monthlyDebts': num monthlyDebts,
        'recommendedInstallment': num recommendedInstallment,
        'maxBorrowingCapacity': num maxBorrowingCapacity,
        'dtiRatio': num dtiRatio,
        'numericScore': int numericScore,
        'riskTier': String riskTier,
        'overIndebted': bool overIndebted,
      } =>
        PreEvaluationDto(
          preloadedFromProfile: preloadedFromProfile,
          nationalId: json['nationalId'] as String?,
          currency: currency,
          monthlyIncome: monthlyIncome.toDouble(),
          monthlyDebts: monthlyDebts.toDouble(),
          recommendedInstallment: recommendedInstallment.toDouble(),
          maxBorrowingCapacity: maxBorrowingCapacity.toDouble(),
          dtiRatio: dtiRatio.toDouble(),
          numericScore: numericScore,
          riskTier: riskTier,
          overIndebted: overIndebted,
        ),
      _ => throw const FormatException('Invalid PreEvaluationResource JSON'),
    };
  }

  CreditScorePreEvaluation toDomain() => CreditScorePreEvaluation(
        preloadedFromProfile: preloadedFromProfile,
        nationalId: nationalId,
        currency: currency,
        monthlyIncome: monthlyIncome,
        monthlyDebts: monthlyDebts,
        recommendedInstallment: recommendedInstallment,
        maxBorrowingCapacity: maxBorrowingCapacity,
        dtiRatio: dtiRatio,
        numericScore: numericScore,
        riskTier: RiskTier.fromApi(riskTier),
        overIndebted: overIndebted,
      );
}

/// DTO for `CreditScoreResource`.
class CreditScoreDto {
  const CreditScoreDto({
    required this.id,
    required this.profileId,
    required this.simulationId,
    required this.currency,
    required this.monthlyIncomeAmount,
    required this.projectedMonthlyInstallmentAmount,
    required this.dtiRatio,
    required this.riskTier,
    required this.rateAdjustment,
    required this.status,
    this.assessmentNotes,
  });

  final String id;
  final String profileId;
  final String simulationId;
  final String currency;
  final double monthlyIncomeAmount;
  final double projectedMonthlyInstallmentAmount;
  final double dtiRatio;
  final String riskTier;
  final double rateAdjustment;
  final String status;
  final String? assessmentNotes;

  factory CreditScoreDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'profileId': String profileId,
        'simulationId': String simulationId,
        'currency': String currency,
        'monthlyIncomeAmount': num monthlyIncomeAmount,
        'projectedMonthlyInstallmentAmount':
          num projectedMonthlyInstallmentAmount,
        'dtiRatio': num dtiRatio,
        'riskTier': String riskTier,
        'rateAdjustment': num rateAdjustment,
        'status': String status,
      } =>
        CreditScoreDto(
          id: id,
          profileId: profileId,
          simulationId: simulationId,
          currency: currency,
          monthlyIncomeAmount: monthlyIncomeAmount.toDouble(),
          projectedMonthlyInstallmentAmount:
              projectedMonthlyInstallmentAmount.toDouble(),
          dtiRatio: dtiRatio.toDouble(),
          riskTier: riskTier,
          rateAdjustment: rateAdjustment.toDouble(),
          status: status,
          assessmentNotes: json['assessmentNotes'] as String?,
        ),
      _ => throw const FormatException('Invalid CreditScoreResource JSON'),
    };
  }

  CreditScore toDomain() => CreditScore(
        id: id,
        profileId: profileId,
        simulationId: simulationId,
        currency: currency,
        monthlyIncomeAmount: monthlyIncomeAmount,
        projectedMonthlyInstallmentAmount: projectedMonthlyInstallmentAmount,
        dtiRatio: dtiRatio,
        riskTier: RiskTier.fromApi(riskTier),
        rateAdjustment: rateAdjustment,
        status: status,
        assessmentNotes: assessmentNotes,
      );
}

/// Request DTO for `PreEvaluateCreditScoreResource`.
class PreEvaluateRequestDto {
  const PreEvaluateRequestDto(this.command);

  final PreEvaluateCommand command;

  Map<String, dynamic> toJson() {
    final normalizedCurrency = command.currency?.trim().toUpperCase();
    return {
      'monthlyIncomeAmount': ?command.monthlyIncomeAmount,
      'monthlyDebtsAmount': ?command.monthlyDebtsAmount,
      'currency': ?normalizedCurrency,
      'termMonths': ?command.termMonths,
      'annualEffectiveRate': ?command.annualEffectiveRate,
      'vehicleId': ?command.vehicleId,
    };
  }
}

/// Request DTO for `EvaluateCreditScoreResource`.
class EvaluateCreditScoreRequestDto {
  const EvaluateCreditScoreRequestDto(this.command);

  final EvaluateCreditScoreCommand command;

  Map<String, dynamic> toJson() => {
        'profileId': command.profileId,
        'simulationId': command.simulationId,
        'monthlyIncomeAmount': command.monthlyIncomeAmount,
        'projectedMonthlyInstallmentAmount':
            command.projectedMonthlyInstallmentAmount,
        'currency': command.currency.trim().toUpperCase(),
      };
}
