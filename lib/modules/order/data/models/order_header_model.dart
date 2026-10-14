// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_shipping_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/models/origin_model.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/models/output_type_model.dart';
import 'package:app_jspecas/modules/result_center/data/models/result_center_model.dart';

// ignore: must_be_immutable
class OrderHeaderModel extends OrderHeader {
  OrderHeaderModel({
    final num? id,
    final DateTime? negotiationDate,
    final String? status,
    final String? statusDescription,
    final String? invoiceStatus,
    required final bool isPendingOrder,
    final num? originId,
    final num? nfeId,
    final bool? nfeAvailable,
    final num? destinyId,
    String? observation,
    String? internalObservation,
    num? sellerId,
    num? orderNumber,
    OutputTypeModel? outputType,
    CustomerModel? customer,
    NegotiationModel? negotiation,
    CompanyModel? stockCompany,
    CompanyModel? company,
    OperationModel? operation,
    ResultCenterModel? resultCenter,
    OriginModel? origin,
    OrderShippingModel? orderShipping,
  }) : super(
          id: id,
          negotiationDate: negotiationDate,
          status: status,
          statusDescription: statusDescription,
          invoiceStatus: invoiceStatus,
          observation: observation,
          internalObservation: internalObservation,
          sellerId: sellerId,
          orderNumber: orderNumber,
          outputType: outputType,
          customer: customer,
          negotiation: negotiation,
          stockCompany: stockCompany,
          company: company,
          operation: operation,
          resultCenter: resultCenter,
          origin: origin,
          orderShipping: orderShipping,
          isPendingOrder: isPendingOrder,
          destinyId: destinyId,
          originId: originId,
          nfeId: nfeId,
          nfeAvailable: nfeAvailable,
        );

  factory OrderHeaderModel.fromJson({required Map<String, dynamic> json}) {
    final Map<String, dynamic>? outputTypeJson = json['tipo_saida'];
    final Map<String, dynamic>? customerJson = json['parceiro'];
    final Map<String, dynamic>? negotiationJson = json['tipo_negociacao'];
    final Map<String, dynamic>? stockCompanyJson = json['empresa_estoque'];
    final Map<String, dynamic>? companyJson = json['empresa_negociacao'];
    final Map<String, dynamic>? operationJson = json['tipo_operacao'];
    final Map<String, dynamic>? resultCenterJson = json['centro_resultado'];
    final Map<String, dynamic>? originJson = json['natureza'];
    final Map<String, dynamic>? orderShippingJson = json['frete'];

    return OrderHeaderModel(
      id: num.tryParse(json['nunota'].toString()),
      negotiationDate: DateFormat('dd/MM/yyyy HH:mm:ss')
          .tryParse(json['dtneg'].toString().replaceAll('\\', '')),
      status: json['statusapp_valor'],
      statusDescription: json['statusapp_detalhe'],
      invoiceStatus: json['statusnota'],
      sellerId: num.tryParse(json['codvend'].toString()),
      orderNumber: num.tryParse(json['numnota'].toString()),
      observation: json['observacao_nota'],
      internalObservation: json['observacao_interna'],
      isPendingOrder: json['pendente'] == 'S',
      originId: num.tryParse(json['nunota_origem'].toString()),
      nfeId: num.tryParse(json['nunota_nfe'].toString()),
      nfeAvailable: json['nfe_disponivel'],
      destinyId: num.tryParse(json['nunota_destino'].toString()),
      outputType: outputTypeJson != null
          ? OutputTypeModel.fromJson(json: outputTypeJson)
          : null,
      customer: customerJson != null
          ? CustomerModel.fromJson(json: customerJson)
          : null,
      negotiation: negotiationJson != null
          ? NegotiationModel.fromJson(json: negotiationJson)
          : null,
      stockCompany: stockCompanyJson != null
          ? CompanyModel.fromJson(json: stockCompanyJson)
          : null,
      company:
          companyJson != null ? CompanyModel.fromJson(json: companyJson) : null,
      operation: operationJson != null
          ? OperationModel.fromJson(json: operationJson)
          : null,
      resultCenter: resultCenterJson != null
          ? ResultCenterModel.fromJson(json: resultCenterJson)
          : null,
      origin:
          originJson != null ? OriginModel.fromJson(json: originJson) : null,
      orderShipping: orderShippingJson != null
          ? OrderShippingModel.fromJson(json: orderShippingJson)
          : null,
    );
  }

  factory OrderHeaderModel.fromEntity({required OrderHeader entity}) {
    return OrderHeaderModel(
      id: entity.id,
      negotiationDate: entity.negotiationDate,
      status: entity.status,
      statusDescription: entity.statusDescription,
      invoiceStatus: entity.invoiceStatus,
      observation: entity.observation,
      internalObservation: entity.internalObservation,
      sellerId: entity.sellerId,
      orderNumber: entity.orderNumber,
      isPendingOrder: entity.isPendingOrder,
      destinyId: entity.destinyId,
      originId: entity.originId,
      nfeId: entity.nfeId,
      nfeAvailable: entity.nfeAvailable,
      outputType: entity.outputType != null
          ? OutputTypeModel.fromEntity(entity: entity.outputType!)
          : null,
      customer: entity.customer != null
          ? CustomerModel.fromEntity(customer: entity.customer!)
          : null,
      negotiation: entity.negotiation != null
          ? NegotiationModel.fromEntity(entity: entity.negotiation!)
          : null,
      stockCompany: entity.stockCompany != null
          ? CompanyModel.fromEntity(company: entity.stockCompany!)
          : null,
      company: entity.company != null
          ? CompanyModel.fromEntity(company: entity.company!)
          : null,
      operation: entity.operation != null
          ? OperationModel.fromEntity(operation: entity.operation!)
          : null,
      resultCenter: entity.resultCenter != null
          ? ResultCenterModel.fromEntity(resultCenter: entity.resultCenter!)
          : null,
      origin: entity.origin != null
          ? OriginModel.fromEntity(origin: entity.origin!)
          : null,
      orderShipping: entity.orderShipping != null
          ? OrderShippingModel.fromEntity(entity: entity.orderShipping!)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nunota': id,
      'dtneg': negotiationDate.toString(),
      'statusapp_valor': status,
      'statusapp_detalhe': statusDescription,
      'statusnota': invoiceStatus,
      'observacao_nota': observation,
      'observacao_interna': internalObservation,
      'codvend': sellerId,
      'numnota': orderNumber,
      'pendente': isPendingOrder ? 'S' : 'N',
      'nunota_origem': originId,
      'nfe_disponivel': nfeId,
      'nunota_nfe': nfeAvailable,
      'nunota_destino': destinyId,
      'tipo_saida': outputType != null
          ? OutputTypeModel.fromEntity(entity: outputType!).toJson()
          : null,
      'parceiro': customer != null
          ? CustomerModel.fromEntity(customer: customer!).toJson()
          : null,
      'tipo_negociacao': negotiation != null
          ? NegotiationModel.fromEntity(entity: negotiation!).toJson()
          : null,
      'empresa_estoque': stockCompany != null
          ? CompanyModel.fromEntity(company: stockCompany!).toJson()
          : null,
      'empresa_negociacao': company != null
          ? CompanyModel.fromEntity(company: company!).toJson()
          : null,
      'tipo_operacao': operation != null
          ? OperationModel.fromEntity(operation: operation!).toJson()
          : null,
      'centro_resultado': resultCenter != null
          ? ResultCenterModel.fromEntity(resultCenter: resultCenter!).toJson()
          : null,
      'natureza': origin != null
          ? OriginModel.fromEntity(origin: origin!).toJson()
          : null,
      'frete': orderShipping != null
          ? OrderShippingModel.fromEntity(entity: orderShipping!).toJson()
          : null,
    };
  }
}
