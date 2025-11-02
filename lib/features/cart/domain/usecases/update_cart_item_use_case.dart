import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class UpdateCartItemUseCase
    implements UseCase<CartSummaryEntity, UpdateCartItemParams> {
  final CartRepository repository;

  const UpdateCartItemUseCase(this.repository);

  @override
  Future<Either<Failure, CartSummaryEntity>> call(
    UpdateCartItemParams params,
  ) async {
    return await repository.updateCartItem(
      productId: params.productId,
      quantity: params.quantity,
    );
  }
}

class UpdateCartItemParams extends Equatable {
  final int productId;
  final int quantity;

  const UpdateCartItemParams({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}
