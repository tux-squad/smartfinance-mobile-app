import 'package:equatable/equatable.dart';

import '../../../iam/domain/value_objects/iam_value_objects.dart';
import '../value_objects/profile_value_objects.dart';

/// Buyer customer profile entity.
class CustomerProfile extends Equatable {
  const CustomerProfile({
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
  final DateTime dateOfBirth;
  final String phoneCountryCode;
  final String mobilePhone;
  final double monthlyIncomeAmount;
  final String monthlyIncomeCurrency;
  final String employmentStatus;

  @override
  List<Object?> get props => [
        id,
        userId,
        email,
        nationalId,
        fullLegalNames,
        dateOfBirth,
        phoneCountryCode,
        mobilePhone,
        monthlyIncomeAmount,
        monthlyIncomeCurrency,
        employmentStatus,
      ];
}

/// RENIEC DNI lookup result used to pre-fill buyer identity details.
class ReniecDniInfo extends Equatable {
  const ReniecDniInfo({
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
  final DateTime? birthDate;
  final String? gender;

  @override
  List<Object?> get props => [
        dni,
        verificationDigit,
        firstNames,
        paternalSurname,
        maternalSurname,
        fullLegalName,
        department,
        province,
        district,
        address,
        fullAddress,
        ubigeoReniec,
        ubigeoSunat,
        ubigeo,
        birthDate,
        gender,
      ];
}

/// Validated command for creating or updating a buyer profile.
class SaveProfileCommand extends Equatable {
  const SaveProfileCommand({
    this.userId,
    required this.email,
    required this.nationalId,
    required this.fullLegalNames,
    required this.dateOfBirth,
    required this.phoneContact,
    required this.monthlyIncome,
    required this.employmentStatus,
  });

  final String? userId;
  final EmailAddress email;
  final NationalId nationalId;
  final String fullLegalNames;
  final DateTime dateOfBirth;
  final PhoneContact phoneContact;
  final MonthlyIncome monthlyIncome;
  final String employmentStatus;

  @override
  List<Object?> get props => [
        userId,
        email,
        nationalId,
        fullLegalNames,
        dateOfBirth,
        phoneContact,
        monthlyIncome,
        employmentStatus,
      ];
}
