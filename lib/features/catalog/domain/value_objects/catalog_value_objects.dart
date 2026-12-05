import 'package:equatable/equatable.dart';

import '../../../../core/domain/failures/failure.dart';
import '../../../../core/domain/result/result.dart';

/// Vehicle condition enum matching the Catalog REST API.
enum VehicleCondition {
  newVehicle('NEW'),
  used('USED');

  const VehicleCondition(this.apiValue);
  final String apiValue;

  static VehicleCondition fromApi(String raw) {
    return switch (raw.toUpperCase()) {
      'NEW' => VehicleCondition.newVehicle,
      'USED' => VehicleCondition.used,
      _ => VehicleCondition.used,
    };
  }
}

/// Vehicle inventory status enum.
enum VehicleStatus {
  active('ACTIVE'),
  reserved('RESERVED'),
  sold('SOLD');

  const VehicleStatus(this.apiValue);
  final String apiValue;

  static VehicleStatus fromApi(String raw) {
    return switch (raw.toUpperCase()) {
      'ACTIVE' => VehicleStatus.active,
      'RESERVED' => VehicleStatus.reserved,
      'SOLD' => VehicleStatus.sold,
      _ => VehicleStatus.active,
    };
  }
}

/// Validated catalog search filter and pagination parameters.
final class VehicleFilter extends Equatable {
  const VehicleFilter._({
    this.brand,
    this.model,
    this.minPrice,
    this.maxPrice,
    this.minYear,
    this.maxYear,
    this.condition,
    this.page = 0,
    this.size = 10,
    this.sort = 'createdAt,desc',
  });

  final String? brand;
  final String? model;
  final double? minPrice;
  final double? maxPrice;
  final int? minYear;
  final int? maxYear;
  final VehicleCondition? condition;
  final int page;
  final int size;
  final String sort;

  static Result<VehicleFilter> create({
    String? brand,
    String? model,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
    VehicleCondition? condition,
    int page = 0,
    int size = 10,
    String sort = 'createdAt,desc',
  }) {
    if (page < 0) {
      return const Err(
        ValidationFailure(message: 'Page index must be zero or positive.'),
      );
    }
    if (size < 1 || size > 50) {
      return const Err(
        ValidationFailure(message: 'Page size must be between 1 and 50.'),
      );
    }
    if (minPrice != null && minPrice < 0) {
      return const Err(
        ValidationFailure(message: 'Minimum price cannot be negative.'),
      );
    }
    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      return const Err(
        ValidationFailure(
          message: 'Minimum price cannot exceed maximum price.',
        ),
      );
    }
    if (minYear != null && maxYear != null && minYear > maxYear) {
      return const Err(
        ValidationFailure(message: 'Minimum year cannot exceed maximum year.'),
      );
    }

    return Success(
      VehicleFilter._(
        brand: brand?.trim().isEmpty == true ? null : brand?.trim(),
        model: model?.trim().isEmpty == true ? null : model?.trim(),
        minPrice: minPrice,
        maxPrice: maxPrice,
        minYear: minYear,
        maxYear: maxYear,
        condition: condition,
        page: page,
        size: size,
        sort: sort,
      ),
    );
  }

  @override
  List<Object?> get props => [
        brand,
        model,
        minPrice,
        maxPrice,
        minYear,
        maxYear,
        condition,
        page,
        size,
        sort,
      ];
}
