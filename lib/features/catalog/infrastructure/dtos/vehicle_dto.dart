import '../../domain/entities/vehicle.dart';
import '../../domain/value_objects/catalog_value_objects.dart';

/// DTO for `VehicleResource` returned by Catalog endpoints.
class VehicleDto {
  const VehicleDto({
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
  final String condition;
  final double priceAmount;
  final String currency;
  final String status;
  final String? imagePath;
  final int? mileage;
  final String? transmission;
  final String? engine;
  final String? traction;
  final List<String> images;
  final bool inspectionVerified;
  final String createdAt;

  factory VehicleDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'userId': String userId,
        'financialEntityId': String financialEntityId,
        'brand': String brand,
        'model': String model,
        'manufactureYear': int manufactureYear,
        'condition': String condition,
        'priceAmount': num priceAmount,
        'currency': String currency,
      } =>
        VehicleDto(
          id: id,
          userId: userId,
          financialEntityId: financialEntityId,
          brand: brand,
          model: model,
          manufactureYear: manufactureYear,
          condition: condition,
          priceAmount: priceAmount.toDouble(),
          currency: currency,
          status: json['status'] as String? ?? 'ACTIVE',
          imagePath: json['imagePath'] as String?,
          mileage: json['mileage'] as int?,
          transmission: json['transmission'] as String?,
          engine: json['engine'] as String?,
          traction: json['traction'] as String?,
          images: (json['images'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
          inspectionVerified: json['inspectionVerified'] as bool? ?? false,
          createdAt: json['createdAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException('Invalid VehicleResource JSON'),
    };
  }

  Vehicle toDomain() => Vehicle(
        id: id,
        userId: userId,
        financialEntityId: financialEntityId,
        brand: brand,
        model: model,
        manufactureYear: manufactureYear,
        condition: VehicleCondition.fromApi(condition),
        priceAmount: priceAmount,
        currency: currency,
        status: VehicleStatus.fromApi(status),
        imagePath: imagePath,
        mileage: mileage,
        transmission: transmission,
        engine: engine,
        traction: traction,
        images: images,
        inspectionVerified: inspectionVerified,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now().toUtc(),
      );
}
