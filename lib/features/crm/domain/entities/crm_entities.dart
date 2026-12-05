import 'package:equatable/equatable.dart';

/// Dealership prospect inquiry entity created by a buyer.
class Prospect extends Equatable {
  const Prospect({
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
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        dealerUserId,
        buyerUserId,
        fullName,
        email,
        phone,
        interestedVehicleId,
        status,
        salesAgentId,
        createdAt,
      ];
}

/// Scheduled vehicle test drive booking entity.
class TestDrive extends Equatable {
  const TestDrive({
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
  final DateTime scheduledDateTime;
  final String status;
  final String? notes;
  final bool reminderConsent;
  final bool reminderSent;

  @override
  List<Object?> get props => [
        id,
        buyerUserId,
        vehicleId,
        dealershipId,
        scheduledDateTime,
        status,
        notes,
        reminderConsent,
        reminderSent,
      ];
}

/// Command to submit a buyer prospect inquiry.
class CreateProspectCommand extends Equatable {
  const CreateProspectCommand({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.interestedVehicleId,
    this.salesAgentId,
  });

  final String fullName;
  final String email;
  final String phone;
  final String interestedVehicleId;
  final String? salesAgentId;

  @override
  List<Object?> get props => [
        fullName,
        email,
        phone,
        interestedVehicleId,
        salesAgentId,
      ];
}

/// Command to schedule a buyer test drive at a dealership.
class ScheduleTestDriveCommand extends Equatable {
  const ScheduleTestDriveCommand({
    required this.vehicleId,
    required this.dealershipId,
    required this.scheduledDateTime,
    this.notes,
    this.sandbox,
    this.reminderConsent,
  });

  final String vehicleId;
  final String dealershipId;
  final DateTime scheduledDateTime;
  final String? notes;
  final bool? sandbox;
  final bool? reminderConsent;

  @override
  List<Object?> get props => [
        vehicleId,
        dealershipId,
        scheduledDateTime,
        notes,
        sandbox,
        reminderConsent,
      ];
}
