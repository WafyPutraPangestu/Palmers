import 'package:equatable/equatable.dart';

class AddressEntity extends Equatable {
  final int id;
  final String? label;
  final String streetAddress;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String fullAddress;
  final bool isDefault;
  final DateTime createdAt;

  const AddressEntity({
    required this.id,
    this.label,
    required this.streetAddress,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.fullAddress,
    required this.isDefault,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    label,
    streetAddress,
    city,
    state,
    postalCode,
    country,
    fullAddress,
    isDefault,
    createdAt,
  ];
}
