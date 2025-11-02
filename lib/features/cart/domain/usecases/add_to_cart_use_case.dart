import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class AddToCartUseCase implements UseCase<CartItemEntity, AddToCartParams> {
  final CartRepository repository;

  const AddToCartUseCase(this.repository);

  @override
  Future<Either<Failure, CartItemEntity>> call(AddToCartParams params) async {
    return await repository.addToCart(
      productId: params.productId,
      quantity: params.quantity,
    );
  }
}

class AddToCartParams extends Equatable {
  final int productId;
  final int quantity;

  const AddToCartParams({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}
