import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/usecase/usecase.dart';
import '../../../../core/errors/failure.dart';
import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetOrdersUseCase implements UseCase<List<OrderEntity>, GetOrdersParams> {
  final OrderRepository repository;

  GetOrdersUseCase(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(
    GetOrdersParams params,
  ) async {
    return await repository.getOrders(
      cursor: params.cursor,
      perPage: params.perPage,
    );
  }
}

class GetOrdersParams extends Equatable {
  final int? cursor;
  final int perPage;

  const GetOrdersParams({this.cursor, this.perPage = 15});

  @override
  List<Object?> get props => [cursor, perPage];
}
