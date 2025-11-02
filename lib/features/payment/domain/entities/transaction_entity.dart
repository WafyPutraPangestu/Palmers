import 'package:equatable/equatable.dart';
import 'transaction_order_entity.dart';
import 'transaction_status_entity.dart';

class TransactionEntity extends Equatable {
  final int id;
  final String transactionId;
  final String orderIdMidtrans;
  final TransactionOrderEntity order;
  final TransactionStatusEntity status;
  final double grossAmount;
  final String? currency;
  final DateTime? transactionTime;
  final DateTime? settlementTime;
  final String? fraudStatus;
  final String? statusMessage;
  final bool isSuccess;
  final bool isFailed;
  final bool isPending;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionEntity({
    required this.id,
    required this.transactionId,
    required this.orderIdMidtrans,
    required this.order,
    required this.status,
    required this.grossAmount,
    this.currency,
    this.transactionTime,
    this.settlementTime,
    this.fraudStatus,
    this.statusMessage,
    required this.isSuccess,
    required this.isFailed,
    required this.isPending,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    transactionId,
    orderIdMidtrans,
    order,
    status,
    grossAmount,
    currency,
    transactionTime,
    settlementTime,
    fraudStatus,
    statusMessage,
    isSuccess,
    isFailed,
    isPending,
    createdAt,
    updatedAt,
  ];
}
