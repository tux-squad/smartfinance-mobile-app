import '../../domain/entities/partner_entities.dart';

/// DTO for `DealershipResource`.
class DealershipDto {
  const DealershipDto({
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

  factory DealershipDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'ruc': String ruc,
        'name': String name,
        'address': String address,
      } =>
        DealershipDto(
          id: id,
          userId: json['userId'] as String?,
          ruc: ruc,
          name: name,
          address: address,
          phone: json['phone'] as String?,
          email: json['email'] as String?,
          website: json['website'] as String?,
          description: json['description'] as String?,
          operatingHours: json['operatingHours'] as String?,
          logoUrl: json['logoUrl'] as String?,
          bannerUrl: json['bannerUrl'] as String?,
          rucVerified: json['rucVerified'] as bool? ?? false,
        ),
      _ => throw const FormatException('Invalid DealershipResource JSON'),
    };
  }

  Dealership toDomain() => Dealership(
        id: id,
        userId: userId,
        ruc: ruc,
        name: name,
        address: address,
        phone: phone,
        email: email,
        website: website,
        description: description,
        operatingHours: operatingHours,
        logoUrl: logoUrl,
        bannerUrl: bannerUrl,
        rucVerified: rucVerified,
      );
}

/// DTO for `RateBenchmark` nested inside `FinancialEntityResource`.
class RateBenchmarkDto {
  const RateBenchmarkDto({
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
  final String? effectiveFrom;

  factory RateBenchmarkDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'rateType': String rateType,
        'annualRate': num annualRate,
        'currency': String currency,
      } =>
        RateBenchmarkDto(
          rateType: rateType,
          annualRate: annualRate.toDouble(),
          currency: currency,
          sourceLabel: json['sourceLabel'] as String?,
          sourceUrl: json['sourceUrl'] as String?,
          effectiveFrom: json['effectiveFrom'] as String?,
        ),
      _ => throw const FormatException('Invalid RateBenchmark JSON'),
    };
  }

  RateBenchmark toDomain() => RateBenchmark(
        rateType: rateType,
        annualRate: annualRate,
        currency: currency,
        sourceLabel: sourceLabel,
        sourceUrl: sourceUrl,
        effectiveFrom:
            effectiveFrom != null ? DateTime.tryParse(effectiveFrom!) : null,
      );
}

/// DTO for `FinancialEntityResource`.
class FinancialEntityDto {
  const FinancialEntityDto({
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
  final List<RateBenchmarkDto> rateBenchmarks;

  factory FinancialEntityDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'ruc': String ruc,
        'name': String name,
      } =>
        FinancialEntityDto(
          id: id,
          userId: json['userId'] as String?,
          ruc: ruc,
          name: name,
          logoUrl: json['logoUrl'] as String?,
          bannerUrl: json['bannerUrl'] as String?,
          rateBenchmarks:
              (json['rateBenchmarks'] as List<dynamic>? ?? const [])
                  .whereType<Map<String, dynamic>>()
                  .map(RateBenchmarkDto.fromJson)
                  .toList(),
        ),
      _ => throw const FormatException('Invalid FinancialEntityResource JSON'),
    };
  }

  FinancialEntity toDomain() => FinancialEntity(
        id: id,
        userId: userId,
        ruc: ruc,
        name: name,
        logoUrl: logoUrl,
        bannerUrl: bannerUrl,
        rateBenchmarks: rateBenchmarks.map((b) => b.toDomain()).toList(),
      );
}
