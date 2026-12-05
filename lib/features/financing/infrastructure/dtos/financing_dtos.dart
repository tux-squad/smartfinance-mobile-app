import '../../domain/entities/financing_entities.dart';

/// DTO for `InstallmentEstimateResource`.
class InstallmentEstimateDto {
  const InstallmentEstimateDto({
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

  factory InstallmentEstimateDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'currency': String currency,
        'vehiclePriceAmount': num vehiclePriceAmount,
        'downPaymentPercentage': num downPaymentPercentage,
        'downPaymentAmount': num downPaymentAmount,
        'financedAmount': num financedAmount,
        'loanTermMonths': int loanTermMonths,
        'annualEffectiveRate': num annualEffectiveRate,
        'estimatedMonthlyInstallment': num estimatedMonthlyInstallment,
      } =>
        InstallmentEstimateDto(
          currency: currency,
          vehiclePriceAmount: vehiclePriceAmount.toDouble(),
          downPaymentPercentage: downPaymentPercentage.toDouble(),
          downPaymentAmount: downPaymentAmount.toDouble(),
          financedAmount: financedAmount.toDouble(),
          loanTermMonths: loanTermMonths,
          annualEffectiveRate: annualEffectiveRate.toDouble(),
          estimatedMonthlyInstallment: estimatedMonthlyInstallment.toDouble(),
        ),
      _ => throw const FormatException(
          'Invalid InstallmentEstimateResource JSON',
        ),
    };
  }

  InstallmentEstimate toDomain() => InstallmentEstimate(
        currency: currency,
        vehiclePriceAmount: vehiclePriceAmount,
        downPaymentPercentage: downPaymentPercentage,
        downPaymentAmount: downPaymentAmount,
        financedAmount: financedAmount,
        loanTermMonths: loanTermMonths,
        annualEffectiveRate: annualEffectiveRate,
        estimatedMonthlyInstallment: estimatedMonthlyInstallment,
      );
}

/// DTO for `FinancialMetricsResource`.
class FinancialMetricsDto {
  const FinancialMetricsDto({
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

  factory FinancialMetricsDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'financedAmount': num financedAmount,
        'downPaymentAmount': num downPaymentAmount,
        'balloonPaymentAmount': num balloonPaymentAmount,
        'tcea': num tcea,
        'tir': num tir,
        'van': num van,
        'totalInterest': num totalInterest,
        'totalAmount': num totalAmount,
      } =>
        FinancialMetricsDto(
          financedAmount: financedAmount.toDouble(),
          downPaymentAmount: downPaymentAmount.toDouble(),
          balloonPaymentAmount: balloonPaymentAmount.toDouble(),
          tcea: tcea.toDouble(),
          tir: tir.toDouble(),
          van: van.toDouble(),
          totalInterest: totalInterest.toDouble(),
          totalAmount: totalAmount.toDouble(),
        ),
      _ => throw const FormatException('Invalid FinancialMetricsResource JSON'),
    };
  }

  FinancialMetrics toDomain() => FinancialMetrics(
        financedAmount: financedAmount,
        downPaymentAmount: downPaymentAmount,
        balloonPaymentAmount: balloonPaymentAmount,
        tcea: tcea,
        tir: tir,
        van: van,
        totalInterest: totalInterest,
        totalAmount: totalAmount,
      );
}

/// DTO for `PaymentPeriodResource`.
class PaymentPeriodDto {
  const PaymentPeriodDto({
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
  final String dueDate;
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

  factory PaymentPeriodDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'periodNumber': int periodNumber,
        'dueDate': String dueDate,
        'daysInPeriod': int daysInPeriod,
        'currency': String currency,
        'initialBalanceAmount': num initialBalanceAmount,
        'interestPaymentAmount': num interestPaymentAmount,
        'principalAmortizationAmount': num principalAmortizationAmount,
        'creditLifeInsuranceAmount': num creditLifeInsuranceAmount,
        'vehicleInsuranceAmount': num vehicleInsuranceAmount,
        'totalInstallmentAmount': num totalInstallmentAmount,
        'finalBalanceAmount': num finalBalanceAmount,
        'graceType': String graceType,
      } =>
        PaymentPeriodDto(
          id: id,
          periodNumber: periodNumber,
          dueDate: dueDate,
          daysInPeriod: daysInPeriod,
          currency: currency,
          initialBalanceAmount: initialBalanceAmount.toDouble(),
          interestPaymentAmount: interestPaymentAmount.toDouble(),
          principalAmortizationAmount: principalAmortizationAmount.toDouble(),
          creditLifeInsuranceAmount: creditLifeInsuranceAmount.toDouble(),
          vehicleInsuranceAmount: vehicleInsuranceAmount.toDouble(),
          totalInstallmentAmount: totalInstallmentAmount.toDouble(),
          finalBalanceAmount: finalBalanceAmount.toDouble(),
          graceType: graceType,
        ),
      _ => throw const FormatException('Invalid PaymentPeriodResource JSON'),
    };
  }

  PaymentPeriod toDomain() => PaymentPeriod(
        id: id,
        periodNumber: periodNumber,
        dueDate: DateTime.parse(dueDate),
        daysInPeriod: daysInPeriod,
        currency: currency,
        initialBalanceAmount: initialBalanceAmount,
        interestPaymentAmount: interestPaymentAmount,
        principalAmortizationAmount: principalAmortizationAmount,
        creditLifeInsuranceAmount: creditLifeInsuranceAmount,
        vehicleInsuranceAmount: vehicleInsuranceAmount,
        totalInstallmentAmount: totalInstallmentAmount,
        finalBalanceAmount: finalBalanceAmount,
        graceType: graceType,
      );
}

/// DTO for `SimulationResource`.
class CreditSimulationDto {
  const CreditSimulationDto({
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
  final FinancialMetricsDto metrics;
  final List<PaymentPeriodDto> paymentSchedule;
  final String createdAt;

  factory CreditSimulationDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'title': String title,
        'userId': String userId,
        'vehicleId': String vehicleId,
        'financialEntityId': String financialEntityId,
        'vehiclePriceAmount': num vehiclePriceAmount,
        'currency': String currency,
        'downPaymentPercentage': num downPaymentPercentage,
        'balloonPaymentPercentage': num balloonPaymentPercentage,
        'annualEffectiveRate': num annualEffectiveRate,
        'loanTermMonths': int loanTermMonths,
        'gracePeriodType': String gracePeriodType,
        'gracePeriodMonths': int gracePeriodMonths,
        'metrics': Map<String, dynamic> metricsJson,
      } =>
        CreditSimulationDto(
          id: id,
          title: title,
          userId: userId,
          vehicleId: vehicleId,
          financialEntityId: financialEntityId,
          vehiclePriceAmount: vehiclePriceAmount.toDouble(),
          currency: currency,
          downPaymentPercentage: downPaymentPercentage.toDouble(),
          balloonPaymentPercentage: balloonPaymentPercentage.toDouble(),
          annualEffectiveRate: annualEffectiveRate.toDouble(),
          loanTermMonths: loanTermMonths,
          gracePeriodType: gracePeriodType,
          gracePeriodMonths: gracePeriodMonths,
          metrics: FinancialMetricsDto.fromJson(metricsJson),
          paymentSchedule:
              (json['paymentSchedule'] as List<dynamic>? ?? const [])
                  .whereType<Map<String, dynamic>>()
                  .map(PaymentPeriodDto.fromJson)
                  .toList(),
          createdAt: json['createdAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException('Invalid SimulationResource JSON'),
    };
  }

  CreditSimulation toDomain() => CreditSimulation(
        id: id,
        title: title,
        userId: userId,
        vehicleId: vehicleId,
        financialEntityId: financialEntityId,
        vehiclePriceAmount: vehiclePriceAmount,
        currency: currency,
        downPaymentPercentage: downPaymentPercentage,
        balloonPaymentPercentage: balloonPaymentPercentage,
        annualEffectiveRate: annualEffectiveRate,
        loanTermMonths: loanTermMonths,
        gracePeriodType: gracePeriodType,
        gracePeriodMonths: gracePeriodMonths,
        metrics: metrics.toDomain(),
        paymentSchedule: paymentSchedule.map((p) => p.toDomain()).toList(),
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now().toUtc(),
      );
}

/// DTO for `MultiBankOfferResource`.
class MultiBankOfferDto {
  const MultiBankOfferDto({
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

  factory MultiBankOfferDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'financialEntityId': String financialEntityId,
        'financialEntityName': String financialEntityName,
        'annualEffectiveRate': num annualEffectiveRate,
        'estimatedMonthlyInstallment': num estimatedMonthlyInstallment,
        'financedAmount': num financedAmount,
        'currency': String currency,
        'loanTermMonths': int loanTermMonths,
      } =>
        MultiBankOfferDto(
          financialEntityId: financialEntityId,
          financialEntityName: financialEntityName,
          annualEffectiveRate: annualEffectiveRate.toDouble(),
          estimatedMonthlyInstallment: estimatedMonthlyInstallment.toDouble(),
          financedAmount: financedAmount.toDouble(),
          currency: currency,
          loanTermMonths: loanTermMonths,
          sourceLabel: json['sourceLabel'] as String?,
        ),
      _ => throw const FormatException('Invalid MultiBankOfferResource JSON'),
    };
  }

  MultiBankOffer toDomain() => MultiBankOffer(
        financialEntityId: financialEntityId,
        financialEntityName: financialEntityName,
        annualEffectiveRate: annualEffectiveRate,
        estimatedMonthlyInstallment: estimatedMonthlyInstallment,
        financedAmount: financedAmount,
        currency: currency,
        loanTermMonths: loanTermMonths,
        sourceLabel: sourceLabel,
      );
}

/// DTO for `CreditApplicationResource`.
class CreditApplicationDto {
  const CreditApplicationDto({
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
  final String createdAt;

  factory CreditApplicationDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'applicantUserId': String applicantUserId,
        'vehicleId': String vehicleId,
        'financialEntityId': String financialEntityId,
        'requestedAmount': num requestedAmount,
        'termMonths': int termMonths,
        'monthlyIncome': num monthlyIncome,
        'currency': String currency,
        'employmentStatus': String employmentStatus,
        'status': String status,
      } =>
        CreditApplicationDto(
          id: id,
          applicantUserId: applicantUserId,
          applicantName: json['applicantName'] as String?,
          vehicleId: vehicleId,
          financialEntityId: financialEntityId,
          simulationId: json['simulationId'] as String?,
          requestedAmount: requestedAmount.toDouble(),
          downPayment: (json['downPayment'] as num?)?.toDouble(),
          termMonths: termMonths,
          monthlyIncome: monthlyIncome.toDouble(),
          currency: currency,
          employmentStatus: employmentStatus,
          status: status,
          notes: json['notes'] as String?,
          sandbox: json['sandbox'] as bool? ?? false,
          createdAt: json['createdAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException(
          'Invalid CreditApplicationResource JSON',
        ),
    };
  }

  CreditApplication toDomain() => CreditApplication(
        id: id,
        applicantUserId: applicantUserId,
        applicantName: applicantName,
        vehicleId: vehicleId,
        financialEntityId: financialEntityId,
        simulationId: simulationId,
        requestedAmount: requestedAmount,
        downPayment: downPayment,
        termMonths: termMonths,
        monthlyIncome: monthlyIncome,
        currency: currency,
        employmentStatus: employmentStatus,
        status: status,
        notes: notes,
        sandbox: sandbox,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now().toUtc(),
      );
}

/// Request DTO for `CreateSimulationResource`.
class CreateSimulationRequestDto {
  const CreateSimulationRequestDto(this.command);

  final CreateSimulationCommand command;

  Map<String, dynamic> toJson() {
    final startDate = command.startDate;
    final formattedDate = startDate != null
        ? '${startDate.year.toString().padLeft(4, '0')}-'
            '${startDate.month.toString().padLeft(2, '0')}-'
            '${startDate.day.toString().padLeft(2, '0')}'
        : null;

    return {
      'title': command.title.trim(),
      'userId': command.userId,
      'vehicleId': command.vehicleId,
      'financialEntityId': command.financialEntityId,
      'vehiclePriceAmount': command.vehiclePriceAmount,
      'currency': command.currency.trim().toUpperCase(),
      'downPaymentPercentage': command.downPaymentPercentage,
      'balloonPaymentPercentage': command.balloonPaymentPercentage,
      'annualEffectiveRate': command.annualEffectiveRate,
      'monthlyCreditLifeInsuranceRate': ?command.monthlyCreditLifeInsuranceRate,
      'discountRate': ?command.discountRate,
      'vehicleInsuranceFeeAmount': ?command.vehicleInsuranceFeeAmount,
      'initialFeesAmount': ?command.initialFeesAmount,
      'vehicleInsuranceType': ?command.vehicleInsuranceType,
      'loanTermMonths': command.loanTermMonths,
      'gracePeriodType': command.gracePeriodType,
      'gracePeriodMonths': command.gracePeriodMonths,
      'startDate': ?formattedDate,
    };
  }
}

/// Request DTO for `CreateCreditApplicationResource`.
class CreateCreditApplicationRequestDto {
  const CreateCreditApplicationRequestDto(this.command);

  final CreateCreditApplicationCommand command;

  Map<String, dynamic> toJson() {
    return {
      'vehicleId': command.vehicleId,
      'financialEntityId': command.financialEntityId,
      'simulationId': ?command.simulationId,
      'requestedAmount': command.requestedAmount,
      'downPayment': ?command.downPayment,
      'termMonths': command.termMonths,
      'monthlyIncome': command.monthlyIncome,
      'currency': command.currency.trim().toUpperCase(),
      'employmentStatus': command.employmentStatus,
    };
  }
}
