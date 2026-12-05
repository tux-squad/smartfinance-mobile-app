import '../../domain/entities/customer_profile.dart';

/// DTO for `ProfileResource`.
class ProfileDto {
  const ProfileDto({
    required this.id,
    required this.userId,
    required this.email,
    required this.nationalId,
    required this.fullLegalNames,
    required this.dateOfBirth,
    required this.phoneCountryCode,
    required this.mobilePhone,
    required this.monthlyIncomeAmount,
    required this.monthlyIncomeCurrency,
    required this.employmentStatus,
  });

  final String id;
  final String userId;
  final String email;
  final String nationalId;
  final String fullLegalNames;
  final String dateOfBirth;
  final String phoneCountryCode;
  final String mobilePhone;
  final double monthlyIncomeAmount;
  final String monthlyIncomeCurrency;
  final String employmentStatus;

  factory ProfileDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'userId': String userId,
        'email': String email,
        'nationalId': String nationalId,
        'fullLegalNames': String fullLegalNames,
        'dateOfBirth': String dateOfBirth,
        'phoneCountryCode': String phoneCountryCode,
        'mobilePhone': String mobilePhone,
        'monthlyIncomeAmount': num monthlyIncomeAmount,
        'monthlyIncomeCurrency': String monthlyIncomeCurrency,
        'employmentStatus': String employmentStatus,
      } =>
        ProfileDto(
          id: id,
          userId: userId,
          email: email,
          nationalId: nationalId,
          fullLegalNames: fullLegalNames,
          dateOfBirth: dateOfBirth,
          phoneCountryCode: phoneCountryCode,
          mobilePhone: mobilePhone,
          monthlyIncomeAmount: monthlyIncomeAmount.toDouble(),
          monthlyIncomeCurrency: monthlyIncomeCurrency,
          employmentStatus: employmentStatus,
        ),
      _ => throw const FormatException('Invalid ProfileResource JSON'),
    };
  }

  CustomerProfile toDomain() => CustomerProfile(
        id: id,
        userId: userId,
        email: email,
        nationalId: nationalId,
        fullLegalNames: fullLegalNames,
        dateOfBirth: DateTime.parse(dateOfBirth),
        phoneCountryCode: phoneCountryCode,
        mobilePhone: mobilePhone,
        monthlyIncomeAmount: monthlyIncomeAmount,
        monthlyIncomeCurrency: monthlyIncomeCurrency,
        employmentStatus: employmentStatus,
      );
}

/// Request DTO for `CreateProfileResource` and `UpdateProfileResource`.
class SaveProfileRequestDto {
  const SaveProfileRequestDto(this.command, {this.includeUserId = false});

  final SaveProfileCommand command;
  final bool includeUserId;

  Map<String, dynamic> toJson() {
    final dob = command.dateOfBirth;
    final formattedDob =
        '${dob.year.toString().padLeft(4, '0')}-'
        '${dob.month.toString().padLeft(2, '0')}-'
        '${dob.day.toString().padLeft(2, '0')}';

    return {
      if (includeUserId && command.userId != null) 'userId': command.userId,
      'email': command.email.value,
      'nationalId': command.nationalId.value,
      'fullLegalNames': command.fullLegalNames,
      'dateOfBirth': formattedDob,
      'phoneCountryCode': command.phoneContact.countryCode,
      'mobilePhone': command.phoneContact.mobilePhone,
      'monthlyIncomeAmount': command.monthlyIncome.amount,
      'monthlyIncomeCurrency': command.monthlyIncome.currency,
      'employmentStatus': command.employmentStatus,
    };
  }
}

/// DTO for `ReniecDniResource`.
class ReniecDniDto {
  const ReniecDniDto({
    required this.dni,
    required this.verificationDigit,
    required this.firstNames,
    required this.paternalSurname,
    required this.maternalSurname,
    required this.fullLegalName,
    required this.department,
    required this.province,
    required this.district,
    required this.address,
    required this.fullAddress,
    required this.ubigeoReniec,
    required this.ubigeoSunat,
    required this.ubigeo,
    this.birthDate,
    this.gender,
  });

  final String dni;
  final String verificationDigit;
  final String firstNames;
  final String paternalSurname;
  final String maternalSurname;
  final String fullLegalName;
  final String department;
  final String province;
  final String district;
  final String address;
  final String fullAddress;
  final String ubigeoReniec;
  final String ubigeoSunat;
  final List<String> ubigeo;
  final String? birthDate;
  final String? gender;

  factory ReniecDniDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'dni': String dni,
        'fullLegalName': String fullLegalName,
      } =>
        ReniecDniDto(
          dni: dni,
          verificationDigit: json['verificationDigit'] as String? ?? '',
          firstNames: json['firstNames'] as String? ?? '',
          paternalSurname: json['paternalSurname'] as String? ?? '',
          maternalSurname: json['maternalSurname'] as String? ?? '',
          fullLegalName: fullLegalName,
          department: json['department'] as String? ?? '',
          province: json['province'] as String? ?? '',
          district: json['district'] as String? ?? '',
          address: json['address'] as String? ?? '',
          fullAddress: json['fullAddress'] as String? ?? '',
          ubigeoReniec: json['ubigeoReniec'] as String? ?? '',
          ubigeoSunat: json['ubigeoSunat'] as String? ?? '',
          ubigeo: (json['ubigeo'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
          birthDate: json['birthDate'] as String?,
          gender: json['gender'] as String?,
        ),
      _ => throw const FormatException('Invalid ReniecDniResource JSON'),
    };
  }

  ReniecDniInfo toDomain() => ReniecDniInfo(
        dni: dni,
        verificationDigit: verificationDigit,
        firstNames: firstNames,
        paternalSurname: paternalSurname,
        maternalSurname: maternalSurname,
        fullLegalName: fullLegalName,
        department: department,
        province: province,
        district: district,
        address: address,
        fullAddress: fullAddress,
        ubigeoReniec: ubigeoReniec,
        ubigeoSunat: ubigeoSunat,
        ubigeo: ubigeo,
        birthDate: birthDate != null ? DateTime.tryParse(birthDate!) : null,
        gender: gender,
      );
}
