import 'package:equatable/equatable.dart';

class TransactionOrderEntity extends Equatable {
  final int id;
  final String orderNumber;
  final String? userName;
  final String? userEmail;

  const TransactionOrderEntity({
    required this.id,
    required this.orderNumber,
    this.userName,
    this.userEmail,
  });

  @override
  List<Object?> get props => [id, orderNumber, userName, userEmail];
}
