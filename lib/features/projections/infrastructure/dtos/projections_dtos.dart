import '../../domain/entities/depreciation_entities.dart';

/// DTO for `VehicleDepreciationSummaryResource`.
class VehicleDepreciationSummaryDto {
  const VehicleDepreciationSummaryDto({
    required this.vehicleId,
    required this.available,
    this.currency,
    this.initialVehiclePriceAmount,
    this.annualDepreciationRate,
    this.projectedValue3YearsAmount,
    this.unavailableReason,
  });

  final String vehicleId;
  final bool available;
  final String? currency;
  final double? initialVehiclePriceAmount;
  final double? annualDepreciationRate;
  final double? projectedValue3YearsAmount;
  final String? unavailableReason;

  factory VehicleDepreciationSummaryDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'vehicleId': String vehicleId,
        'available': bool available,
      } =>
        VehicleDepreciationSummaryDto(
          vehicleId: vehicleId,
          available: available,
          currency: json['currency'] as String?,
          initialVehiclePriceAmount:
              (json['initialVehiclePriceAmount'] as num?)?.toDouble(),
          annualDepreciationRate:
              (json['annualDepreciationRate'] as num?)?.toDouble(),
          projectedValue3YearsAmount:
              (json['projectedValue3YearsAmount'] as num?)?.toDouble(),
          unavailableReason: json['unavailableReason'] as String?,
        ),
      _ => throw const FormatException(
          'Invalid VehicleDepreciationSummaryResource JSON',
        ),
    };
  }

  VehicleDepreciationSummary toDomain() => VehicleDepreciationSummary(
        vehicleId: vehicleId,
        available: available,
        currency: currency,
        initialVehiclePriceAmount: initialVehiclePriceAmount,
        annualDepreciationRate: annualDepreciationRate,
        projectedValue3YearsAmount: projectedValue3YearsAmount,
        unavailableReason: unavailableReason,
      );
}

/// DTO for `DepreciationProjectionResource`.
class DepreciationProjectionDto {
  const DepreciationProjectionDto({
    required this.id,
    required this.vehicleId,
    required this.simulationId,
    required this.currency,
    required this.initialVehiclePriceAmount,
    required this.manufactureYear,
    required this.motorizationType,
    required this.annualDepreciationRate,
    required this.projectedValue2YearsAmount,
    required this.projectedValue3YearsAmount,
    required this.projectedValue5YearsAmount,
    required this.balloonPaymentAmount,
    this.recommendedAction,
    this.advisoryNotes,
  });

  final String id;
  final String vehicleId;
  final String simulationId;
  final String currency;
  final double initialVehiclePriceAmount;
  final int manufactureYear;
  final String motorizationType;
  final double annualDepreciationRate;
  final double projectedValue2YearsAmount;
  final double projectedValue3YearsAmount;
  final double projectedValue5YearsAmount;
  final double balloonPaymentAmount;
  final String? recommendedAction;
  final String? advisoryNotes;

  factory DepreciationProjectionDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'vehicleId': String vehicleId,
        'simulationId': String simulationId,
        'currency': String currency,
        'initialVehiclePriceAmount': num initialVehiclePriceAmount,
        'manufactureYear': int manufactureYear,
        'motorizationType': String motorizationType,
        'annualDepreciationRate': num annualDepreciationRate,
        'projectedValue2YearsAmount': num projectedValue2YearsAmount,
        'projectedValue3YearsAmount': num projectedValue3YearsAmount,
        'projectedValue5YearsAmount': num projectedValue5YearsAmount,
        'balloonPaymentAmount': num balloonPaymentAmount,
      } =>
        DepreciationProjectionDto(
          id: id,
          vehicleId: vehicleId,
          simulationId: simulationId,
          currency: currency,
          initialVehiclePriceAmount: initialVehiclePriceAmount.toDouble(),
          manufactureYear: manufactureYear,
          motorizationType: motorizationType,
          annualDepreciationRate: annualDepreciationRate.toDouble(),
          projectedValue2YearsAmount: projectedValue2YearsAmount.toDouble(),
          projectedValue3YearsAmount: projectedValue3YearsAmount.toDouble(),
          projectedValue5YearsAmount: projectedValue5YearsAmount.toDouble(),
          balloonPaymentAmount: balloonPaymentAmount.toDouble(),
          recommendedAction: json['recommendedAction'] as String?,
          advisoryNotes: json['advisoryNotes'] as String?,
        ),
      _ => throw const FormatException(
          'Invalid DepreciationProjectionResource JSON',
        ),
    };
  }

  DepreciationProjection toDomain() => DepreciationProjection(
        id: id,
        vehicleId: vehicleId,
        simulationId: simulationId,
        currency: currency,
        initialVehiclePriceAmount: initialVehiclePriceAmount,
        manufactureYear: manufactureYear,
        motorizationType: motorizationType,
        annualDepreciationRate: annualDepreciationRate,
        projectedValue2YearsAmount: projectedValue2YearsAmount,
        projectedValue3YearsAmount: projectedValue3YearsAmount,
        projectedValue5YearsAmount: projectedValue5YearsAmount,
        balloonPaymentAmount: balloonPaymentAmount,
        recommendedAction: recommendedAction,
        advisoryNotes: advisoryNotes,
      );
}

/// Request DTO for `CalculateDepreciationProjectionResource`.
class CalculateDepreciationRequestDto {
  const CalculateDepreciationRequestDto(this.command);

  final CalculateDepreciationCommand command;

  Map<String, dynamic> toJson() => {
        'vehicleId': command.vehicleId,
        'simulationId': command.simulationId,
        'initialVehiclePriceAmount': command.initialVehiclePriceAmount,
        'currency': command.currency.trim().toUpperCase(),
        'manufactureYear': command.manufactureYear,
        'motorizationType': command.motorizationType,
        'balloonPaymentAmount': command.balloonPaymentAmount,
      };
}
