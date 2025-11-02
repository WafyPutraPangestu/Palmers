import 'package:equatable/equatable.dart';

abstract class CategoryDetailEvent extends Equatable {
  const CategoryDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoryDetailEvent extends CategoryDetailEvent {
  final int id;

  const LoadCategoryDetailEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class RefreshCategoryDetailEvent extends CategoryDetailEvent {
  final int id;

  const RefreshCategoryDetailEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
