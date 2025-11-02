import 'package:equatable/equatable.dart';

class TransactionStatusEntity extends Equatable {
  final String value;
  final String label;
  final String color;

  const TransactionStatusEntity({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  List<Object?> get props => [value, label, color];
}
