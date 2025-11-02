import 'package:equatable/equatable.dart';

abstract class AdminProductDetailEvent extends Equatable {
  const AdminProductDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductDetailEvent extends AdminProductDetailEvent {
  final String id;

  const LoadProductDetailEvent({required this.id});

  @override
  List<Object> get props => [id];
}
