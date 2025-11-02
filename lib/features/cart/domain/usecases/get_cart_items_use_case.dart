import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class GetCartItemsUseCase
    implements UseCase<List<CartItemEntity>, GetCartItemsParams> {
  final CartRepository repository;

  const GetCartItemsUseCase(this.repository);

  @override
  Future<Either<Failure, List<CartItemEntity>>> call(
    GetCartItemsParams params,
  ) async {
    return await repository.getCartItems(
      cursor: params.cursor,
      perPage: params.perPage,
    );
  }
}

class GetCartItemsParams extends Equatable {
  final int? cursor;
  final int perPage;

  const GetCartItemsParams({this.cursor, this.perPage = 15});

  @override
  List<Object?> get props => [cursor, perPage];
}
