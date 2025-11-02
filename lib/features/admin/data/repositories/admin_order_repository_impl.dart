import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/app_error.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/admin/data/datasources/admin_order_remote_data_source.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';

class AdminOrderRepositoryImpl implements AdminOrderRepository {
  final AdminOrderRemoteDataSource remoteDataSource;

  const AdminOrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<OrderEntity>>> getAdminOrders({
    int? cursor,
    int perPage = 15,
    String? search,
    String? status,
    String? dateFrom,
    String? dateTo,
    int? userId,
  }) async {
    try {
      final result = await remoteDataSource.getAdminOrders(
        cursor: cursor,
        perPage: perPage,
        search: search,
        status: status,
        dateFrom: dateFrom,
        dateTo: dateTo,
        userId: userId,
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
      AppLogger.logger.e('Error fetching admin orders: $e');
      return Left(ServerFailure('Gagal mengambil data pesanan'));
    }
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> getAdminOrderById(
    String id,
  ) async {
    try {
      final result = await remoteDataSource.getAdminOrderById(id);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching admin order detail: $e');
      return Left(ServerFailure('Gagal mengambil detail pesanan'));
    }
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> updateOrderStatus(
    String id,
    String status,
  ) async {
    try {
      final result = await remoteDataSource.updateOrderStatus(id, status);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error updating order status: $e');
      return Left(ServerFailure('Gagal memperbarui status pesanan'));
    }
  }

  @override
  Future<Either<Failure, List<int>>> exportOrdersPdf(
    Map<String, dynamic> filters,
  ) async {
    try {
      final result = await remoteDataSource.exportOrdersPdf(filters);

      if (result.success && result.data != null) {
        return Right(result.data!);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error exporting orders PDF: $e');
      return Left(ServerFailure('Gagal mengexport PDF'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getOrderStatistics() async {
    try {
      final result = await remoteDataSource.getOrderStatistics();

      if (result.success && result.data != null) {
        return Right(result.data!);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching order statistics: $e');
      return Left(ServerFailure('Gagal mengambil statistik pesanan'));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getStatusOptions() async {
    try {
      final result = await remoteDataSource.getStatusOptions();

      if (result.success && result.data != null) {
        return Right(result.data!);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching status options: $e');
      return Left(ServerFailure('Gagal mengambil opsi status'));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getUserOptions() async {
    try {
      final result = await remoteDataSource.getUserOptions();

      if (result.success && result.data != null) {
        return Right(result.data!);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching user options: $e');
      return Left(ServerFailure('Gagal mengambil data pengguna'));
    }
  }
}
