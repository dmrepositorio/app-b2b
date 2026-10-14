// Package imports:
import 'package:equatable/equatable.dart';

class Clearance extends Equatable {
  final num id;
  final num eventId;
  final String eventDescription;
  final String tableName;
  final num? sequence;
  final num? sequenceCascade;
  final DateTime requestDate;
  final String? description;
  final num? limit;
  final num? applicant;
  final num actualValue;
  final num? approvedValue;
  final num? percentage;
  final num? approver;
  final num? totalValue;
  final num? previousValue;
  final num? previousPercentage;
  final String? eventType;
  final bool? canEditApprover;
  final bool? canEditActualValue;
  final String? clearanceHash;

  const Clearance({
    required this.id,
    required this.eventId,
    required this.eventDescription,
    required this.tableName,
    required this.sequence,
    required this.sequenceCascade,
    required this.requestDate,
    required this.description,
    required this.limit,
    required this.applicant,
    required this.actualValue,
    required this.approvedValue,
    required this.percentage,
    this.approver,
    this.totalValue,
    this.previousValue,
    this.previousPercentage,
    this.eventType,
    this.canEditApprover,
    this.canEditActualValue,
    this.clearanceHash,
  });

  @override
  List<Object?> get props => [
        id,
        eventId,
        eventDescription,
        tableName,
        sequence,
        sequenceCascade,
        requestDate,
        description,
        approver,
        limit,
        applicant,
        totalValue,
        actualValue,
        approvedValue,
        previousValue,
        percentage,
        previousPercentage,
        eventType,
        canEditApprover,
        canEditActualValue,
        clearanceHash,
      ];
}
