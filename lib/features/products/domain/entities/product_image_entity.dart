import 'package:equatable/equatable.dart';

class ProductImageEntity extends Equatable {
  final int id;
  final String path;
  final String url;
  final int order;

  const ProductImageEntity({
    required this.id,
    required this.path,
    required this.url,
    required this.order,
  });

  @override
  List<Object?> get props => [id, path, url, order];
}
