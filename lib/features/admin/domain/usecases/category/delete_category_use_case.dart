import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/category/domain/repositories/category_repository.dart';

class DeleteCategoryUseCase implements UseCase<bool, DeleteCategoryParams> {
  final CategoryRepository repository;

  const DeleteCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteCategoryParams params) async {
    return await repository.deleteCategory(params.id);
  }
}

class DeleteCategoryParams extends Equatable {
  final int id;

  const DeleteCategoryParams({required this.id});

  @override
  List<Object> get props => [id];
}
