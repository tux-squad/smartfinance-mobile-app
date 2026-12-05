import 'package:equatable/equatable.dart';

import '../value_objects/catalog_value_objects.dart';

/// Vehicle catalog aggregate entity.
class Vehicle extends Equatable {
  const Vehicle({
    required this.id,
    required this.userId,
    required this.financialEntityId,
    required this.brand,
    required this.model,
    required this.manufactureYear,
    required this.condition,
    required this.priceAmount,
    required this.currency,
    required this.status,
    required this.images,
    required this.inspectionVerified,
    required this.createdAt,
    this.imagePath,
    this.mileage,
    this.transmission,
    this.engine,
    this.traction,
  });

  final String id;
  final String userId;
  final String financialEntityId;
  final String brand;
  final String model;
  final int manufactureYear;
  final VehicleCondition condition;
  final double priceAmount;
  final String currency;
  final VehicleStatus status;
  final String? imagePath;
  final int? mileage;
  final String? transmission;
  final String? engine;
  final String? traction;
  final List<String> images;
  final bool inspectionVerified;
  final DateTime createdAt;

  String get displayName => '$brand $model ($manufactureYear)';

  @override
  List<Object?> get props => [
        id,
        userId,
        financialEntityId,
        brand,
        model,
        manufactureYear,
        condition,
        priceAmount,
        currency,
        status,
        imagePath,
        mileage,
        transmission,
        engine,
        traction,
        images,
        inspectionVerified,
        createdAt,
      ];
}

/// Side-by-side comparison summary of 2 to 3 selected vehicles.
class VehicleComparison extends Equatable {
  const VehicleComparison({
    required this.vehicles,
    required this.lowestPriceVehicleId,
    required this.newestYearVehicleId,
  });

  final List<Vehicle> vehicles;
  final String lowestPriceVehicleId;
  final String newestYearVehicleId;

  @override
  List<Object?> get props => [
        vehicles,
        lowestPriceVehicleId,
        newestYearVehicleId,
      ];
}
