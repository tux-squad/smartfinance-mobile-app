import 'package:equatable/equatable.dart';

/// Credit risk tier returned by pre-evaluation and formal scoring.
enum RiskTier {
  lowRisk('LOW_RISK'),
  moderateRisk('MODERATE_RISK'),
  highRisk('HIGH_RISK');

  const RiskTier(this.apiValue);
  final String apiValue;

  static RiskTier fromApi(String raw) {
    return switch (raw.toUpperCase()) {
      'LOW_RISK' => RiskTier.lowRisk,
      'MODERATE_RISK' => RiskTier.moderateRisk,
      'HIGH_RISK' => RiskTier.highRisk,
      _ => RiskTier.moderateRisk,
    };
  }
}

/// Pre-evaluation result (300 - 950 numeric score, DTI, borrowing capacity).
class CreditScorePreEvaluation extends Equatable {
  const CreditScorePreEvaluation({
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
  final RiskTier riskTier;
  final bool overIndebted;

  @override
  List<Object?> get props => [
        preloadedFromProfile,
        nationalId,
        currency,
        monthlyIncome,
        monthlyDebts,
        recommendedInstallment,
        maxBorrowingCapacity,
        dtiRatio,
        numericScore,
        riskTier,
        overIndebted,
      ];
}

/// Formal credit score evaluation linked to a profile and simulation.
class CreditScore extends Equatable {
  const CreditScore({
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
  final RiskTier riskTier;
  final double rateAdjustment;
  final String status;
  final String? assessmentNotes;

  @override
  List<Object?> get props => [
        id,
        profileId,
        simulationId,
        currency,
        monthlyIncomeAmount,
        projectedMonthlyInstallmentAmount,
        dtiRatio,
        riskTier,
        rateAdjustment,
        status,
        assessmentNotes,
      ];
}

/// Custom pre-evaluation request command.
class PreEvaluateCommand extends Equatable {
  const PreEvaluateCommand({
    this.monthlyIncomeAmount,
    this.monthlyDebtsAmount,
    this.currency,
    this.termMonths,
    this.annualEffectiveRate,
    this.vehicleId,
  });

  final double? monthlyIncomeAmount;
  final double? monthlyDebtsAmount;
  final String? currency;
  final int? termMonths;
  final double? annualEffectiveRate;
  final String? vehicleId;

  @override
  List<Object?> get props => [
        monthlyIncomeAmount,
        monthlyDebtsAmount,
        currency,
        termMonths,
        annualEffectiveRate,
        vehicleId,
      ];
}

/// Formal credit score evaluation command.
class EvaluateCreditScoreCommand extends Equatable {
  const EvaluateCreditScoreCommand({
    required this.profileId,
    required this.simulationId,
    required this.monthlyIncomeAmount,
    required this.projectedMonthlyInstallmentAmount,
    required this.currency,
  });

  final String profileId;
  final String simulationId;
  final double monthlyIncomeAmount;
  final double projectedMonthlyInstallmentAmount;
  final String currency;

  @override
  List<Object?> get props => [
        profileId,
        simulationId,
        monthlyIncomeAmount,
        projectedMonthlyInstallmentAmount,
        currency,
      ];
}
