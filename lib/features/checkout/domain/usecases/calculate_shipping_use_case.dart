import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/checkout_entity.dart';
import '../repositories/checkout_repository.dart';

class CalculateShippingUseCase
    implements UseCase<ShippingEntity, CalculateShippingParams> {
  final CheckoutRepository repository;

  const CalculateShippingUseCase(this.repository);

  @override
  Future<Either<Failure, ShippingEntity>> call(
    CalculateShippingParams params,
  ) async {
    return await repository.calculateShipping(params.addressId);
  }
}

class CalculateShippingParams extends Equatable {
  final int addressId;

  const CalculateShippingParams({required this.addressId});

  @override
  List<Object?> get props => [addressId];
}
