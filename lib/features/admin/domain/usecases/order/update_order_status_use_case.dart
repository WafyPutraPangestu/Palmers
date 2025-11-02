import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';

class UpdateOrderStatusUseCase
    implements UseCase<OrderDetailEntity, UpdateOrderStatusParams> {
  final AdminOrderRepository repository;

  const UpdateOrderStatusUseCase(this.repository);

  @override
  Future<Either<Failure, OrderDetailEntity>> call(
    UpdateOrderStatusParams params,
  ) async {
    return await repository.updateOrderStatus(params.id, params.status);
  }
}

class UpdateOrderStatusParams extends Equatable {
  final String id;
  final String status;

  const UpdateOrderStatusParams({required this.id, required this.status});

  @override
  List<Object?> get props => [id, status];
}
