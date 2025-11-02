import 'package:dartz/dartz.dart';
import 'package:palmers/features/orders/domain/entities/order_tracking_entity.dart';
import '../../../../core/errors/failure.dart';
import '../entities/order_entity.dart';
import '../entities/order_detail_entity.dart';
import '../entities/resume_payment_entity.dart'; // Import baru

abstract class OrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getOrders({
    int? cursor,
    int perPage = 15,
  });

  Future<Either<Failure, OrderDetailEntity>> getOrderById(int orderId);

  Future<Either<Failure, ResumePaymentEntity>> resumePayment(
    int orderId,
  ); // Update return type

  Future<Either<Failure, OrderTrackingData>> getOrderTracking(int orderId);
}

class OrderTrackingData {
  final OrderTrackingEntity order;
  final LocationEntity storeLocation;
  final AddressTrackingEntity? userAddress;

  const OrderTrackingData({
    required this.order,
    required this.storeLocation,
    this.userAddress,
  });
}
