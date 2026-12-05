import '../../domain/entities/ai_consultation.dart';

/// DTO for `AiConsultationResource`.
class AiConsultationDto {
  const AiConsultationDto({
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
  final String createdAt;

  factory AiConsultationDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'userId': String userId,
        'prompt': String prompt,
        'recommendationText': String recommendationText,
      } =>
        AiConsultationDto(
          id: id,
          userId: userId,
          prompt: prompt,
          monthlyIncome: (json['monthlyIncome'] as num?)?.toDouble(),
          maxBudget: (json['maxBudget'] as num?)?.toDouble(),
          currency: json['currency'] as String?,
          recommendationText: recommendationText,
          recommendedVehicleCategory:
              json['recommendedVehicleCategory'] as String?,
          estimatedMaxMonthlyFee:
              (json['estimatedMaxMonthlyFee'] as num?)?.toDouble(),
          createdAt: json['createdAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException('Invalid AiConsultationResource JSON'),
    };
  }

  AiConsultation toDomain() => AiConsultation(
        id: id,
        userId: userId,
        prompt: prompt,
        monthlyIncome: monthlyIncome,
        maxBudget: maxBudget,
        currency: currency,
        recommendationText: recommendationText,
        recommendedVehicleCategory: recommendedVehicleCategory,
        estimatedMaxMonthlyFee: estimatedMaxMonthlyFee,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now().toUtc(),
      );
}

/// Request DTO for `CreateAiConsultationResource`.
class AskAiConsultationRequestDto {
  const AskAiConsultationRequestDto(this.command);

  final AskAiConsultationCommand command;

  Map<String, dynamic> toJson() {
    final normalizedCurrency = command.currency?.trim().toUpperCase();
    return {
      'prompt': command.prompt.trim(),
      'monthlyIncome': ?command.monthlyIncome,
      'maxBudget': ?command.maxBudget,
      'currency': ?normalizedCurrency,
    };
  }
}
