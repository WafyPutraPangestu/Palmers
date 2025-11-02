import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';

class GetAdminOrderByIdUseCase
    implements UseCase<OrderDetailEntity, GetAdminOrderByIdParams> {
  final AdminOrderRepository repository;

  const GetAdminOrderByIdUseCase(this.repository);

  @override
  Future<Either<Failure, OrderDetailEntity>> call(
    GetAdminOrderByIdParams params,
  ) async {
    return await repository.getAdminOrderById(params.id);
  }
}

class GetAdminOrderByIdParams extends Equatable {
  final String id;

  const GetAdminOrderByIdParams({required this.id});

  @override
  List<Object?> get props => [id];
}
