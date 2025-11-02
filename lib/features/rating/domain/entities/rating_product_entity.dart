import 'package:equatable/equatable.dart';

class RatingProductEntity extends Equatable {
  final int id;
  final String name;
  final String slug;
  final double price;
  final String? primaryImageUrl;

  const RatingProductEntity({
    required this.id,
    required this.name,
    required this.slug,
    required this.price,
    this.primaryImageUrl,
  });

  @override
  List<Object?> get props => [id, name, slug, price, primaryImageUrl];
}
