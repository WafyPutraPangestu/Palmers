import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/order_repository.dart';

class GetOrderDetailUseCase
    implements UseCase<OrderDetailEntity, GetOrderDetailParams> {
  final OrderRepository repository;

  GetOrderDetailUseCase(this.repository);

  @override
  Future<Either<Failure, OrderDetailEntity>> call(
    GetOrderDetailParams params,
  ) async {
    return await repository.getOrderById(params.orderId);
  }
}

class GetOrderDetailParams extends Equatable {
  final int orderId;

  const GetOrderDetailParams({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
