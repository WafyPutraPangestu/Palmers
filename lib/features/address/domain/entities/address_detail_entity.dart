import 'package:equatable/equatable.dart';

class AddressDetailEntity extends Equatable {
  final int id;
  final String? label;
  final String streetAddress;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final double? latitude;
  final double? longitude;
  final String? placeId;
  final String fullAddress;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AddressDetailEntity({
    required this.id,
    this.label,
    required this.streetAddress,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.latitude,
    this.longitude,
    this.placeId,
    required this.fullAddress,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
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
    latitude,
    longitude,
    placeId,
    fullAddress,
    isDefault,
    createdAt,
    updatedAt,
  ];
}
