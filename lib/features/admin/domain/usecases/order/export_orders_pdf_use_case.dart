import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';

class ExportOrdersPdfUseCase
    implements UseCase<List<int>, ExportOrdersPdfParams> {
  final AdminOrderRepository repository;

  const ExportOrdersPdfUseCase(this.repository);

  @override
  Future<Either<Failure, List<int>>> call(ExportOrdersPdfParams params) async {
    return await repository.exportOrdersPdf(params.filters);
  }
}

class ExportOrdersPdfParams extends Equatable {
  final Map<String, dynamic> filters;

  const ExportOrdersPdfParams({required this.filters});

  @override
  List<Object?> get props => [filters];
}
