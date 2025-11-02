import 'package:dartz/dartz.dart';
import 'package:palmers/core/utils/app_logger.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/resume_payment_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';
import '../models/order_tracking_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;

  const OrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<OrderEntity>>> getOrders({
    int? cursor,
    int perPage = 15,
  }) async {
    try {
      final result = await remoteDataSource.getOrders(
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
      AppLogger.logger.e('Error fetching orders: $e');
      return Left(ServerFailure('Gagal mengambil data pesanan'));
    }
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> getOrderById(int orderId) async {
    try {
      final result = await remoteDataSource.getOrderById(orderId);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching order detail: $e');
      return Left(ServerFailure('Gagal mengambil detail pesanan'));
    }
  }

  @override
  Future<Either<Failure, ResumePaymentEntity>> resumePayment(
    int orderId,
  ) async {
    try {
      final result = await remoteDataSource.resumePayment(orderId);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error resuming payment: $e');
      return Left(ServerFailure('Gagal melanjutkan pembayaran'));
    }
  }

  @override
  Future<Either<Failure, OrderTrackingData>> getOrderTracking(
    int orderId,
  ) async {
    try {
      final result = await remoteDataSource.getOrderTracking(orderId);

      if (result.success && result.data != null) {
        final data = result.data!;

        final order = OrderTrackingModel.fromJson(data['order']).toEntity();
        final storeLocation = LocationModel.fromJson(
          data['store_location'],
        ).toEntity();
        final userAddress = data['user_address'] != null
            ? AddressTrackingModel.fromJson(data['user_address']).toEntity()
            : null;

        return Right(
          OrderTrackingData(
            order: order,
            storeLocation: storeLocation,
            userAddress: userAddress,
          ),
        );
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching order tracking: $e');
      return Left(ServerFailure('Gagal mengambil data tracking pesanan'));
    }
  }
}
