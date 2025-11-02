import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class RemoveFromCartUseCase
    implements UseCase<CartSummaryEntity, RemoveFromCartParams> {
  final CartRepository repository;

  const RemoveFromCartUseCase(this.repository);

  @override
  Future<Either<Failure, CartSummaryEntity>> call(
    RemoveFromCartParams params,
  ) async {
    return await repository.removeFromCart(params.productId);
  }
}

class RemoveFromCartParams extends Equatable {
  final int productId;

  const RemoveFromCartParams({required this.productId});

  @override
  List<Object?> get props => [productId];
}
