import '../../domain/entities/transaction_order_entity.dart';

class TransactionOrderModel extends TransactionOrderEntity {
  const TransactionOrderModel({
    required super.id,
    required super.orderNumber,
    super.userName,
    super.userEmail,
  });

  factory TransactionOrderModel.fromJson(Map<String, dynamic> json) {
    return TransactionOrderModel(
      id: json['id'] as int? ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      userName: json['user_name']?.toString(),
      userEmail: json['user_email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'user_name': userName,
      'user_email': userEmail,
    };
  }

  TransactionOrderEntity toEntity() {
    return TransactionOrderEntity(
      id: id,
      orderNumber: orderNumber,
      userName: userName,
      userEmail: userEmail,
    );
  }
}
