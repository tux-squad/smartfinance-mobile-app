import 'package:equatable/equatable.dart';

/// Public quick installment estimate result.
class InstallmentEstimate extends Equatable {
  const InstallmentEstimate({
    required this.currency,
    required this.vehiclePriceAmount,
    required this.downPaymentPercentage,
    required this.downPaymentAmount,
    required this.financedAmount,
    required this.loanTermMonths,
    required this.annualEffectiveRate,
    required this.estimatedMonthlyInstallment,
  });

  final String currency;
  final double vehiclePriceAmount;
  final double downPaymentPercentage;
  final double downPaymentAmount;
  final double financedAmount;
  final int loanTermMonths;
  final double annualEffectiveRate;
  final double estimatedMonthlyInstallment;

  @override
  List<Object?> get props => [
        currency,
        vehiclePriceAmount,
        downPaymentPercentage,
        downPaymentAmount,
        financedAmount,
        loanTermMonths,
        annualEffectiveRate,
        estimatedMonthlyInstallment,
      ];
}

/// Financial metrics calculated under SBS French amortization methodology.
class FinancialMetrics extends Equatable {
  const FinancialMetrics({
    required this.financedAmount,
    required this.downPaymentAmount,
    required this.balloonPaymentAmount,
    required this.tcea,
    required this.tir,
    required this.van,
    required this.totalInterest,
    required this.totalAmount,
  });

  final double financedAmount;
  final double downPaymentAmount;
  final double balloonPaymentAmount;
  final double tcea;
  final double tir;
  final double van;
  final double totalInterest;
  final double totalAmount;

  @override
  List<Object?> get props => [
        financedAmount,
        downPaymentAmount,
        balloonPaymentAmount,
        tcea,
        tir,
        van,
        totalInterest,
        totalAmount,
      ];
}

/// Single installment period in an SBS credit payment schedule.
class PaymentPeriod extends Equatable {
  const PaymentPeriod({
    required this.id,
    required this.periodNumber,
    required this.dueDate,
    required this.daysInPeriod,
    required this.currency,
    required this.initialBalanceAmount,
    required this.interestPaymentAmount,
    required this.principalAmortizationAmount,
    required this.creditLifeInsuranceAmount,
    required this.vehicleInsuranceAmount,
    required this.totalInstallmentAmount,
    required this.finalBalanceAmount,
    required this.graceType,
  });

  final String id;
  final int periodNumber;
  final DateTime dueDate;
  final int daysInPeriod;
  final String currency;
  final double initialBalanceAmount;
  final double interestPaymentAmount;
  final double principalAmortizationAmount;
  final double creditLifeInsuranceAmount;
  final double vehicleInsuranceAmount;
  final double totalInstallmentAmount;
  final double finalBalanceAmount;
  final String graceType;

  @override
  List<Object?> get props => [
        id,
        periodNumber,
        dueDate,
        daysInPeriod,
        currency,
        initialBalanceAmount,
        interestPaymentAmount,
        principalAmortizationAmount,
        creditLifeInsuranceAmount,
        vehicleInsuranceAmount,
        totalInstallmentAmount,
        finalBalanceAmount,
        graceType,
      ];
}

/// Full vehicle credit simulation aggregate.
class CreditSimulation extends Equatable {
  const CreditSimulation({
    required this.id,
    required this.title,
    required this.userId,
    required this.vehicleId,
    required this.financialEntityId,
    required this.vehiclePriceAmount,
    required this.currency,
    required this.downPaymentPercentage,
    required this.balloonPaymentPercentage,
    required this.annualEffectiveRate,
    required this.loanTermMonths,
    required this.gracePeriodType,
    required this.gracePeriodMonths,
    required this.metrics,
    required this.paymentSchedule,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String userId;
  final String vehicleId;
  final String financialEntityId;
  final double vehiclePriceAmount;
  final String currency;
  final double downPaymentPercentage;
  final double balloonPaymentPercentage;
  final double annualEffectiveRate;
  final int loanTermMonths;
  final String gracePeriodType;
  final int gracePeriodMonths;
  final FinancialMetrics metrics;
  final List<PaymentPeriod> paymentSchedule;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        title,
        userId,
        vehicleId,
        financialEntityId,
        vehiclePriceAmount,
        currency,
        downPaymentPercentage,
        balloonPaymentPercentage,
        annualEffectiveRate,
        loanTermMonths,
        gracePeriodType,
        gracePeriodMonths,
        metrics,
        paymentSchedule,
        createdAt,
      ];
}

/// Bank comparison offer derived from an existing simulation.
class MultiBankOffer extends Equatable {
  const MultiBankOffer({
    required this.financialEntityId,
    required this.financialEntityName,
    required this.annualEffectiveRate,
    required this.estimatedMonthlyInstallment,
    required this.financedAmount,
    required this.currency,
    required this.loanTermMonths,
    this.sourceLabel,
  });

  final String financialEntityId;
  final String financialEntityName;
  final double annualEffectiveRate;
  final double estimatedMonthlyInstallment;
  final double financedAmount;
  final String currency;
  final int loanTermMonths;
  final String? sourceLabel;

  @override
  List<Object?> get props => [
        financialEntityId,
        financialEntityName,
        annualEffectiveRate,
        estimatedMonthlyInstallment,
        financedAmount,
        currency,
        loanTermMonths,
        sourceLabel,
      ];
}

/// Submitted buyer credit application entity.
class CreditApplication extends Equatable {
  const CreditApplication({
    required this.id,
    required this.applicantUserId,
    required this.vehicleId,
    required this.financialEntityId,
    required this.requestedAmount,
    required this.termMonths,
    required this.monthlyIncome,
    required this.currency,
    required this.employmentStatus,
    required this.status,
    required this.sandbox,
    required this.createdAt,
    this.applicantName,
    this.simulationId,
    this.downPayment,
    this.notes,
  });

  final String id;
  final String applicantUserId;
  final String? applicantName;
  final String vehicleId;
  final String financialEntityId;
  final String? simulationId;
  final double requestedAmount;
  final double? downPayment;
  final int termMonths;
  final double monthlyIncome;
  final String currency;
  final String employmentStatus;
  final String status;
  final String? notes;
  final bool sandbox;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        applicantUserId,
        applicantName,
        vehicleId,
        financialEntityId,
        simulationId,
        requestedAmount,
        downPayment,
        termMonths,
        monthlyIncome,
        currency,
        employmentStatus,
        status,
        notes,
        sandbox,
        createdAt,
      ];
}

/// Command for creating a full credit simulation.
class CreateSimulationCommand extends Equatable {
  const CreateSimulationCommand({
    required this.title,
    required this.userId,
    required this.vehicleId,
    required this.financialEntityId,
    required this.vehiclePriceAmount,
    required this.currency,
    required this.downPaymentPercentage,
    required this.balloonPaymentPercentage,
    required this.annualEffectiveRate,
    required this.loanTermMonths,
    required this.gracePeriodType,
    required this.gracePeriodMonths,
    this.monthlyCreditLifeInsuranceRate,
    this.discountRate,
    this.vehicleInsuranceFeeAmount,
    this.initialFeesAmount,
    this.vehicleInsuranceType,
    this.startDate,
  });

  final String title;
  final String userId;
  final String vehicleId;
  final String financialEntityId;
  final double vehiclePriceAmount;
  final String currency;
  final double downPaymentPercentage;
  final double balloonPaymentPercentage;
  final double annualEffectiveRate;
  final double? monthlyCreditLifeInsuranceRate;
  final double? discountRate;
  final double? vehicleInsuranceFeeAmount;
  final double? initialFeesAmount;
  final String? vehicleInsuranceType;
  final int loanTermMonths;
  final String gracePeriodType;
  final int gracePeriodMonths;
  final DateTime? startDate;

  @override
  List<Object?> get props => [
        title,
        userId,
        vehicleId,
        financialEntityId,
        vehiclePriceAmount,
        currency,
        downPaymentPercentage,
        balloonPaymentPercentage,
        annualEffectiveRate,
        monthlyCreditLifeInsuranceRate,
        discountRate,
        vehicleInsuranceFeeAmount,
        initialFeesAmount,
        vehicleInsuranceType,
        loanTermMonths,
        gracePeriodType,
        gracePeriodMonths,
        startDate,
      ];
}

/// Command for submitting a direct credit application.
class CreateCreditApplicationCommand extends Equatable {
  const CreateCreditApplicationCommand({
    required this.vehicleId,
    required this.financialEntityId,
    required this.requestedAmount,
    required this.termMonths,
    required this.monthlyIncome,
    required this.currency,
    required this.employmentStatus,
    this.simulationId,
    this.downPayment,
  });

  final String vehicleId;
  final String financialEntityId;
  final String? simulationId;
  final double requestedAmount;
  final double? downPayment;
  final int termMonths;
  final double monthlyIncome;
  final String currency;
  final String employmentStatus;

  @override
  List<Object?> get props => [
        vehicleId,
        financialEntityId,
        simulationId,
        requestedAmount,
        downPayment,
        termMonths,
        monthlyIncome,
        currency,
        employmentStatus,
      ];
}
