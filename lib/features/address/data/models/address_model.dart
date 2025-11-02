import '../../domain/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    required super.id,
    super.label,
    required super.streetAddress,
    required super.city,
    required super.state,
    required super.postalCode,
    required super.country,
    required super.fullAddress,
    required super.isDefault,
    required super.createdAt,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: _parseIntSafely(json['id']) ?? 0,
      label: json['label']?.toString(),
      streetAddress: json['street_address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      postalCode: json['postal_code']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      fullAddress: json['full_address']?.toString() ?? '',
      isDefault: json['is_default'] ?? false,
      createdAt: _parseDateTimeSafely(json['created_at']),
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is String) {
      return int.tryParse(value);
    }

    if (value is double) return value.toInt();

    return null;
  }

  static DateTime _parseDateTimeSafely(dynamic value) {
    if (value == null) return DateTime.now();

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'street_address': streetAddress,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'full_address': fullAddress,
      'is_default': isDefault,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AddressEntity toEntity() => AddressEntity(
    id: id,
    label: label,
    streetAddress: streetAddress,
    city: city,
    state: state,
    postalCode: postalCode,
    country: country,
    fullAddress: fullAddress,
    isDefault: isDefault,
    createdAt: createdAt,
  );
}
