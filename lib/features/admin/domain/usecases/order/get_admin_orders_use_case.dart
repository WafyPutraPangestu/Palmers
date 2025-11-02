import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

class GetAdminOrdersUseCase
    implements UseCase<List<OrderEntity>, GetAdminOrdersParams> {
  final AdminOrderRepository repository;

  const GetAdminOrdersUseCase(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(
    GetAdminOrdersParams params,
  ) async {
    return await repository.getAdminOrders(
      cursor: params.cursor,
      perPage: params.perPage,
      search: params.search,
      status: params.status,
      dateFrom: params.dateFrom,
      dateTo: params.dateTo,
      userId: params.userId,
    );
  }
}

class GetAdminOrdersParams extends Equatable {
  final int? cursor;
  final int perPage;
  final String? search;
  final String? status;
  final String? dateFrom;
  final String? dateTo;
  final int? userId;

  const GetAdminOrdersParams({
    this.cursor,
    this.perPage = 15,
    this.search,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.userId,
  });

  @override
  List<Object?> get props => [
    cursor,
    perPage,
    search,
    status,
    dateFrom,
    dateTo,
    userId,
  ];
}
