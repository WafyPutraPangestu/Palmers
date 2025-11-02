import 'package:dartz/dartz.dart';
import 'package:palmers/core/utils/app_logger.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;

  const CartRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems({
    int? cursor,
    int perPage = 15,
  }) async {
    try {
      final result = await remoteDataSource.getCartItems(
        cursor: cursor,
        perPage: perPage,
      );

      if (result.success) {
        final entities = result.data.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching cart items: $e');
      return Left(ServerFailure('Gagal mengambil data keranjang'));
    }
  }

  @override
  Future<Either<Failure, CartSummaryEntity>> getCartSummary() async {
    try {
      final result = await remoteDataSource.getCartSummary();

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching cart summary: $e');
      return Left(ServerFailure('Gagal mengambil ringkasan keranjang'));
    }
  }

  @override
  Future<Either<Failure, CartItemEntity>> addToCart({
    required int productId,
    required int quantity,
  }) async {
    try {
      final result = await remoteDataSource.addToCart(
        productId: productId,
        quantity: quantity,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error adding to cart: $e');
      return Left(ServerFailure('Gagal menambahkan ke keranjang'));
    }
  }

  @override
  Future<Either<Failure, CartSummaryEntity>> updateCartItem({
    required int productId,
    required int quantity,
  }) async {
    try {
      final result = await remoteDataSource.updateCartItem(
        productId: productId,
        quantity: quantity,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error updating cart item: $e');
      return Left(ServerFailure('Gagal memperbarui item keranjang'));
    }
  }

  @override
  Future<Either<Failure, CartSummaryEntity>> removeFromCart(
    int productId,
  ) async {
    try {
      final result = await remoteDataSource.removeFromCart(productId);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error removing from cart: $e');
      return Left(ServerFailure('Gagal menghapus item dari keranjang'));
    }
  }

  @override
  Future<Either<Failure, CartSummaryEntity>> clearCart() async {
    try {
      final result = await remoteDataSource.clearCart();

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error clearing cart: $e');
      return Left(ServerFailure('Gagal mengosongkan keranjang'));
    }
  }
}
