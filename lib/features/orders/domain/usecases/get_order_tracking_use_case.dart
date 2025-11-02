import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/usecase/usecase.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/order_repository.dart';

class GetOrderTrackingUseCase
    implements UseCase<OrderTrackingData, GetOrderTrackingParams> {
  final OrderRepository repository;

  GetOrderTrackingUseCase(this.repository);

  @override
  Future<Either<Failure, OrderTrackingData>> call(
    GetOrderTrackingParams params,
  ) async {
    return await repository.getOrderTracking(params.orderId);
  }
}

class GetOrderTrackingParams extends Equatable {
  final int orderId;

  const GetOrderTrackingParams({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
