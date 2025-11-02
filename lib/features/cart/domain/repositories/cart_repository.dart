import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/cart_entity.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItemEntity>>> getCartItems({
    int? cursor,
    int perPage = 15,
  });

  Future<Either<Failure, CartSummaryEntity>> getCartSummary();

  Future<Either<Failure, CartItemEntity>> addToCart({
    required int productId,
    required int quantity,
  });

  Future<Either<Failure, CartSummaryEntity>> updateCartItem({
    required int productId,
    required int quantity,
  });

  Future<Either<Failure, CartSummaryEntity>> removeFromCart(int productId);

  Future<Either<Failure, CartSummaryEntity>> clearCart();
}
