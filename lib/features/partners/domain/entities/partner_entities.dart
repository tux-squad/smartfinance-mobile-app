import 'package:equatable/equatable.dart';

/// Public automotive dealership entity.
class Dealership extends Equatable {
  const Dealership({
    required this.id,
    required this.ruc,
    required this.name,
    required this.address,
    this.userId,
    this.phone,
    this.email,
    this.website,
    this.description,
    this.operatingHours,
    this.logoUrl,
    this.bannerUrl,
    this.rucVerified = false,
  });

  final String id;
  final String? userId;
  final String ruc;
  final String name;
  final String address;
  final String? phone;
  final String? email;
  final String? website;
  final String? description;
  final String? operatingHours;
  final String? logoUrl;
  final String? bannerUrl;
  final bool rucVerified;

  @override
  List<Object?> get props => [
        id,
        userId,
        ruc,
        name,
        address,
        phone,
        email,
        website,
        description,
        operatingHours,
        logoUrl,
        bannerUrl,
        rucVerified,
      ];
}

/// Published interest rate benchmark for a financial entity.
class RateBenchmark extends Equatable {
  const RateBenchmark({
    required this.rateType,
    required this.annualRate,
    required this.currency,
    this.sourceLabel,
    this.sourceUrl,
    this.effectiveFrom,
  });

  final String rateType;
  final double annualRate;
  final String currency;
  final String? sourceLabel;
  final String? sourceUrl;
  final DateTime? effectiveFrom;

  @override
  List<Object?> get props => [
        rateType,
        annualRate,
        currency,
        sourceLabel,
        sourceUrl,
        effectiveFrom,
      ];
}

/// Partner financial institution / bank entity.
class FinancialEntity extends Equatable {
  const FinancialEntity({
    required this.id,
    required this.ruc,
    required this.name,
    required this.rateBenchmarks,
    this.userId,
    this.logoUrl,
    this.bannerUrl,
  });

  final String id;
  final String? userId;
  final String ruc;
  final String name;
  final String? logoUrl;
  final String? bannerUrl;
  final List<RateBenchmark> rateBenchmarks;

  @override
  List<Object?> get props => [
        id,
        userId,
        ruc,
        name,
        logoUrl,
        bannerUrl,
        rateBenchmarks,
      ];
}
