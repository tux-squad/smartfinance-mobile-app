import '../../domain/entities/crm_entities.dart';

/// DTO for `ProspectResource`.
class ProspectDto {
  const ProspectDto({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.interestedVehicleId,
    required this.status,
    required this.createdAt,
    this.dealerUserId,
    this.buyerUserId,
    this.salesAgentId,
  });

  final String id;
  final String? dealerUserId;
  final String? buyerUserId;
  final String fullName;
  final String email;
  final String phone;
  final String interestedVehicleId;
  final String status;
  final String? salesAgentId;
  final String createdAt;

  factory ProspectDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'fullName': String fullName,
        'email': String email,
        'phone': String phone,
        'interestedVehicleId': String interestedVehicleId,
        'status': String status,
      } =>
        ProspectDto(
          id: id,
          dealerUserId: json['dealerUserId'] as String?,
          buyerUserId: json['buyerUserId'] as String?,
          fullName: fullName,
          email: email,
          phone: phone,
          interestedVehicleId: interestedVehicleId,
          status: status,
          salesAgentId: json['salesAgentId'] as String?,
          createdAt: json['createdAt'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ),
      _ => throw const FormatException('Invalid ProspectResource JSON'),
    };
  }

  Prospect toDomain() => Prospect(
        id: id,
        dealerUserId: dealerUserId,
        buyerUserId: buyerUserId,
        fullName: fullName,
        email: email,
        phone: phone,
        interestedVehicleId: interestedVehicleId,
        status: status,
        salesAgentId: salesAgentId,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now().toUtc(),
      );
}

/// DTO for `TestDriveResource`.
class TestDriveDto {
  const TestDriveDto({
    required this.id,
    required this.buyerUserId,
    required this.vehicleId,
    required this.dealershipId,
    required this.scheduledDateTime,
    required this.status,
    this.notes,
    this.reminderConsent = false,
    this.reminderSent = false,
  });

  final String id;
  final String buyerUserId;
  final String vehicleId;
  final String dealershipId;
  final String scheduledDateTime;
  final String status;
  final String? notes;
  final bool reminderConsent;
  final bool reminderSent;

  factory TestDriveDto.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'buyerUserId': String buyerUserId,
        'vehicleId': String vehicleId,
        'dealershipId': String dealershipId,
        'scheduledDateTime': String scheduledDateTime,
        'status': String status,
      } =>
        TestDriveDto(
          id: id,
          buyerUserId: buyerUserId,
          vehicleId: vehicleId,
          dealershipId: dealershipId,
          scheduledDateTime: scheduledDateTime,
          status: status,
          notes: json['notes'] as String?,
          reminderConsent: json['reminderConsent'] as bool? ?? false,
          reminderSent: json['reminderSent'] as bool? ?? false,
        ),
      _ => throw const FormatException('Invalid TestDriveResource JSON'),
    };
  }

  TestDrive toDomain() => TestDrive(
        id: id,
        buyerUserId: buyerUserId,
        vehicleId: vehicleId,
        dealershipId: dealershipId,
        scheduledDateTime: DateTime.parse(scheduledDateTime),
        status: status,
        notes: notes,
        reminderConsent: reminderConsent,
        reminderSent: reminderSent,
      );
}

/// Request DTO for `CreateProspectResource`.
class CreateProspectRequestDto {
  const CreateProspectRequestDto(this.command);

  final CreateProspectCommand command;

  Map<String, dynamic> toJson() => {
        'fullName': command.fullName.trim(),
        'email': command.email.trim().toLowerCase(),
        'phone': command.phone.trim(),
        'interestedVehicleId': command.interestedVehicleId,
        'salesAgentId': ?command.salesAgentId,
      };
}

/// Request DTO for `ScheduleTestDriveResource`.
class ScheduleTestDriveRequestDto {
  const ScheduleTestDriveRequestDto(this.command);

  final ScheduleTestDriveCommand command;

  Map<String, dynamic> toJson() => {
        'vehicleId': command.vehicleId,
        'dealershipId': command.dealershipId,
        'scheduledDateTime': command.scheduledDateTime.toIso8601String(),
        'notes': ?command.notes,
        'sandbox': ?command.sandbox,
        'reminderConsent': ?command.reminderConsent,
      };
}
