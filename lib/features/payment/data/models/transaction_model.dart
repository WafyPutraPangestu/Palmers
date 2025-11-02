import '../../domain/entities/transaction_entity.dart';
import 'transaction_order_model.dart';
import 'transaction_status_model.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.transactionId,
    required super.orderIdMidtrans,
    required super.order,
    required super.status,
    required super.grossAmount,
    super.currency,
    super.transactionTime,
    super.settlementTime,
    super.fraudStatus,
    super.statusMessage,
    required super.isSuccess,
    required super.isFailed,
    required super.isPending,
    required super.createdAt,
    required super.updatedAt,
  });
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: _parseIntSafely(json['id']) ?? 0,
      transactionId: json['transaction_id']?.toString() ?? '',
      orderIdMidtrans: json['order_id_midtrans']?.toString() ?? '',
      order: TransactionOrderModel.fromJson(json['order'] ?? {}),
      status: TransactionStatusModel.fromJson(json['status'] ?? {}),
      grossAmount: _parseDoubleSafely(json['gross_amount']) ?? 0.0,
      currency: json['currency']?.toString(),
      transactionTime: _parseNullableDateTimeSafely(json['transaction_time']),
      settlementTime: _parseNullableDateTimeSafely(json['settlement_time']),
      fraudStatus: json['fraud_status']?.toString(),
      statusMessage: json['status_message']?.toString(),
      isSuccess: json['is_success'] == true || json['is_success'] == 1,
      isFailed: json['is_failed'] == true || json['is_failed'] == 1,
      isPending: json['is_pending'] == true || json['is_pending'] == 1,
      createdAt: _parseDateTimeSafely(json['created_at']),
      updatedAt: _parseDateTimeSafely(json['updated_at']),
    );
  }
  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _parseDoubleSafely(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime _parseDateTimeSafely(dynamic value) {
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  static DateTime? _parseNullableDateTimeSafely(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'order_id_midtrans': orderIdMidtrans,
      'order': (order as TransactionOrderModel).toJson(),
      'status': (status as TransactionStatusModel).toJson(),
      'gross_amount': grossAmount,
      'currency': currency,
      'transaction_time': transactionTime?.toIso8601String(),
      'settlement_time': settlementTime?.toIso8601String(),
      'fraud_status': fraudStatus,
      'status_message': statusMessage,
      'is_success': isSuccess,
      'is_failed': isFailed,
      'is_pending': isPending,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  TransactionEntity toEntity() => TransactionEntity(
    id: id,
    transactionId: transactionId,
    orderIdMidtrans: orderIdMidtrans,
    order: (order as TransactionOrderModel).toEntity(),
    status: (status as TransactionStatusModel).toEntity(),
    grossAmount: grossAmount,
    currency: currency,
    transactionTime: transactionTime,
    settlementTime: settlementTime,
    fraudStatus: fraudStatus,
    statusMessage: statusMessage,
    isSuccess: isSuccess,
    isFailed: isFailed,
    isPending: isPending,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
