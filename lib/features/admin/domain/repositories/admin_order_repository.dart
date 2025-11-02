import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';

abstract class AdminOrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getAdminOrders({
    int? cursor,
    int perPage = 15,
    String? search,
    String? status,
    String? dateFrom,
    String? dateTo,
    int? userId,
  });

  Future<Either<Failure, OrderDetailEntity>> getAdminOrderById(String id);

  Future<Either<Failure, OrderDetailEntity>> updateOrderStatus(
    String id,
    String status,
  );

  Future<Either<Failure, List<int>>> exportOrdersPdf(
    Map<String, dynamic> filters,
  );

  Future<Either<Failure, Map<String, dynamic>>> getOrderStatistics();

  Future<Either<Failure, List<Map<String, dynamic>>>> getStatusOptions();

  Future<Either<Failure, List<Map<String, dynamic>>>> getUserOptions();
}
