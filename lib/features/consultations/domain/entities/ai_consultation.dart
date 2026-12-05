import 'package:equatable/equatable.dart';

/// AI financial consultation response entity.
class AiConsultation extends Equatable {
  const AiConsultation({
    required this.id,
    required this.userId,
    required this.prompt,
    required this.recommendationText,
    required this.createdAt,
    this.monthlyIncome,
    this.maxBudget,
    this.currency,
    this.recommendedVehicleCategory,
    this.estimatedMaxMonthlyFee,
  });

  final String id;
  final String userId;
  final String prompt;
  final double? monthlyIncome;
  final double? maxBudget;
  final String? currency;
  final String recommendationText;
  final String? recommendedVehicleCategory;
  final double? estimatedMaxMonthlyFee;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        prompt,
        monthlyIncome,
        maxBudget,
        currency,
        recommendationText,
        recommendedVehicleCategory,
        estimatedMaxMonthlyFee,
        createdAt,
      ];
}

/// Command to ask the AI financial advisor.
class AskAiConsultationCommand extends Equatable {
  const AskAiConsultationCommand({
    required this.prompt,
    this.monthlyIncome,
    this.maxBudget,
    this.currency,
  });

  final String prompt;
  final double? monthlyIncome;
  final double? maxBudget;
  final String? currency;

  @override
  List<Object?> get props => [prompt, monthlyIncome, maxBudget, currency];
}
