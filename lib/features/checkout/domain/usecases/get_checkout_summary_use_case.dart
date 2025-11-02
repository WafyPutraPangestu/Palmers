import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/checkout_entity.dart';
import '../repositories/checkout_repository.dart';

class GetCheckoutSummaryUseCase
    implements UseCase<CheckoutSummaryEntity, GetCheckoutSummaryParams> {
  final CheckoutRepository repository;

  const GetCheckoutSummaryUseCase(this.repository);

  @override
  Future<Either<Failure, CheckoutSummaryEntity>> call(
    GetCheckoutSummaryParams params,
  ) async {
    return await repository.getCheckoutSummary(params.selectedItemIds);
  }
}

class GetCheckoutSummaryParams extends Equatable {
  final List<int> selectedItemIds;

  const GetCheckoutSummaryParams({required this.selectedItemIds});

  @override
  List<Object?> get props => [selectedItemIds];
}
