import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/checkout_entity.dart';
import '../repositories/checkout_repository.dart';

class ProcessCheckoutUseCase
    implements UseCase<CheckoutResultEntity, ProcessCheckoutParams> {
  final CheckoutRepository repository;

  const ProcessCheckoutUseCase(this.repository);

  @override
  Future<Either<Failure, CheckoutResultEntity>> call(
    ProcessCheckoutParams params,
  ) async {
    return await repository.processCheckout(
      selectedItemIds: params.selectedItemIds,
      addressId: params.addressId,
    );
  }
}

class ProcessCheckoutParams extends Equatable {
  final List<int> selectedItemIds;
  final int addressId;

  const ProcessCheckoutParams({
    required this.selectedItemIds,
    required this.addressId,
  });

  @override
  List<Object?> get props => [selectedItemIds, addressId];
}
