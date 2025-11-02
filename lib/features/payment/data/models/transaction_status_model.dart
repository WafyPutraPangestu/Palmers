import '../../domain/entities/transaction_status_entity.dart';

class TransactionStatusModel extends TransactionStatusEntity {
  const TransactionStatusModel({
    required super.value,
    required super.label,
    required super.color,
  });

  factory TransactionStatusModel.fromJson(Map<String, dynamic> json) {
    return TransactionStatusModel(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label, 'color': color};
  }

  TransactionStatusEntity toEntity() {
    return TransactionStatusEntity(value: value, label: label, color: color);
  }
}
