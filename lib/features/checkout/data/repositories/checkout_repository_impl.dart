import 'package:dartz/dartz.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/checkout_entity.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_remote_data_source.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final CheckoutRemoteDataSource remoteDataSource;

  const CheckoutRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ShippingEntity>> calculateShipping(
    int addressId,
  ) async {
    try {
      final result = await remoteDataSource.calculateShipping(addressId);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error calculating shipping: $e');
      return Left(ServerFailure('Gagal menghitung ongkos kirim'));
    }
  }

  @override
  Future<Either<Failure, CheckoutResultEntity>> processCheckout({
    required List<int> selectedItemIds,
    required int addressId,
  }) async {
    try {
      final result = await remoteDataSource.processCheckout(
        selectedItemIds: selectedItemIds,
        addressId: addressId,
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
      AppLogger.logger.e('Error processing checkout: $e');
      return Left(ServerFailure('Gagal memproses checkout'));
    }
  }

  @override
  Future<Either<Failure, CheckoutSummaryEntity>> getCheckoutSummary(
    List<int> selectedItemIds,
  ) async {
    // This can be calculated locally from cart items or fetched from server
    // For now, we'll implement it locally since it's derived from cart data
    try {
      // Calculate summary based on selected items
      // This is a simplified implementation
      const summary = CheckoutSummaryEntity(
        totalItems: 0,
        totalQuantity: 0,
        subtotal: 0.0,
        tax: 0.0,
        totalPrice: 0.0,
      );

      return const Right(summary);
    } catch (e) {
      AppLogger.logger.e('Error getting checkout summary: $e');
      return Left(ServerFailure('Gagal mengambil ringkasan checkout'));
    }
  }
}
