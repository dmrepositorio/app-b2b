// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';

class ClearanceModel extends Clearance {
  const ClearanceModel({
    required num id,
    required num eventId,
    required String eventDescription,
    required String tableName,
    required num? sequence,
    required num? sequenceCascade,
    required DateTime requestDate,
    required String? description,
    required num? approver,
    required num? limit,
    required num? applicant,
    required num? totalValue,
    required num actualValue,
    required num? approvedValue,
    required num? previousValue,
    required num? percentage,
    required num? previousPercentage,
    required String? eventType,
    required bool? canEditApprover,
    required bool? canEditActualValue,
    required String? clearanceHash,
  }) : super(
          id: id,
          eventId: eventId,
          eventDescription: eventDescription,
          tableName: tableName,
          sequence: sequence,
          sequenceCascade: sequenceCascade,
          requestDate: requestDate,
          description: description,
          approver: approver,
          limit: limit,
          applicant: applicant,
          totalValue: totalValue,
          actualValue: actualValue,
          approvedValue: approvedValue,
          previousValue: previousValue,
          percentage: percentage,
          previousPercentage: previousPercentage,
          eventType: eventType,
          canEditApprover: canEditApprover,
          canEditActualValue: canEditActualValue,
          clearanceHash: clearanceHash,
        );

  factory ClearanceModel.fromJson({required Map<String, dynamic> json}) {
    return ClearanceModel(
      id: num.parse(json['chave'].toString()),
      eventId: num.parse(json['evento'].toString()),
      eventDescription: json['descricaoEvento'],
      tableName: json['tabela'],
      sequence: num.tryParse(json['sequencia'].toString()),
      sequenceCascade: num.tryParse(json['seqCascata'].toString()),
      requestDate: DateFormat('dd/MM/yyyy HH:mm')
          .parse(json['dhSolicitacao'].replaceAll('\\', '')),
      description: json['descricao'],
      approver: num.tryParse(json['liberador'].toString()),
      limit: num.tryParse(json['limite'].toString()),
      applicant: num.tryParse(json['solicitante'].toString()),
      totalValue: num.tryParse(json['valorTotal'].toString()),
      actualValue: num.parse(json['valorAtual'].toString()),
      approvedValue: num.tryParse(json['valorLiberado'].toString()),
      previousValue: num.tryParse(json['vlrSolicitadoAnterior'].toString()),
      percentage: num.tryParse(json['porcentagem'].toString()),
      previousPercentage: num.tryParse(json['porcentagemAnterior'].toString()),
      eventType: json['tipoEvento'],
      canEditApprover: json['editaLiberador'],
      canEditActualValue: json['editaVlrAtual'],
      clearanceHash: json['hashLiberacao'],
    );
  }

  factory ClearanceModel.fromEntity({required Clearance clearance}) {
    return ClearanceModel(
      id: clearance.id,
      eventId: clearance.eventId,
      eventDescription: clearance.eventDescription,
      tableName: clearance.tableName,
      sequence: clearance.sequence,
      sequenceCascade: clearance.sequenceCascade,
      requestDate: clearance.requestDate,
      description: clearance.description,
      approver: clearance.approver,
      limit: clearance.limit,
      applicant: clearance.applicant,
      totalValue: clearance.totalValue,
      actualValue: clearance.actualValue,
      approvedValue: clearance.approvedValue,
      previousValue: clearance.previousValue,
      percentage: clearance.percentage,
      previousPercentage: clearance.previousPercentage,
      eventType: clearance.eventType,
      canEditApprover: clearance.canEditApprover,
      canEditActualValue: clearance.canEditActualValue,
      clearanceHash: clearance.clearanceHash,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chave': id,
      'evento': eventId,
      'descricaoEvento': eventDescription,
      'tabela': tableName,
      'sequencia': sequence,
      'seqCascata': sequenceCascade,
      'dhSolicitacao': DateFormat('dd/MM/yyyy HH:mm').format(requestDate),
      'descricao': description,
      'liberador': approver,
      'limite': limit,
      'solicitante': applicant,
      'valorTotal': totalValue,
      'valorAtual': actualValue,
      'valorLiberado': approvedValue,
      'vlrSolicitadoAnterior': previousValue,
      'porcentagem': percentage,
      'porcentagemAnterior': previousPercentage,
      'tipoEvento': eventType,
      'editaLiberador': canEditApprover,
      'editaVlrAtual': canEditActualValue,
      'hashLiberacao': clearanceHash,
    };
  }
}
