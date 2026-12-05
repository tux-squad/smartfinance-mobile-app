import 'package:equatable/equatable.dart';

/// Public 3-year vehicle depreciation summary for buyers and visitors.
class VehicleDepreciationSummary extends Equatable {
  const VehicleDepreciationSummary({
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

  @override
  List<Object?> get props => [
        vehicleId,
        available,
        currency,
        initialVehiclePriceAmount,
        annualDepreciationRate,
        projectedValue3YearsAmount,
        unavailableReason,
      ];
}

/// Full depreciation projection linked to a vehicle and credit simulation.
class DepreciationProjection extends Equatable {
  const DepreciationProjection({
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

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        simulationId,
        currency,
        initialVehiclePriceAmount,
        manufactureYear,
        motorizationType,
        annualDepreciationRate,
        projectedValue2YearsAmount,
        projectedValue3YearsAmount,
        projectedValue5YearsAmount,
        balloonPaymentAmount,
        recommendedAction,
        advisoryNotes,
      ];
}

/// Command to calculate and persist a vehicle depreciation projection.
class CalculateDepreciationCommand extends Equatable {
  const CalculateDepreciationCommand({
    required this.vehicleId,
    required this.simulationId,
    required this.initialVehiclePriceAmount,
    required this.currency,
    required this.manufactureYear,
    required this.motorizationType,
    required this.balloonPaymentAmount,
  });

  final String vehicleId;
  final String simulationId;
  final double initialVehiclePriceAmount;
  final String currency;
  final int manufactureYear;
  final String motorizationType;
  final double balloonPaymentAmount;

  @override
  List<Object?> get props => [
        vehicleId,
        simulationId,
        initialVehiclePriceAmount,
        currency,
        manufactureYear,
        motorizationType,
        balloonPaymentAmount,
      ];
}
