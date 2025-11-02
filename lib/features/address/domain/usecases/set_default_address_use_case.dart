import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/address_detail_entity.dart';
import '../repositories/address_repository.dart';

class SetDefaultAddressUseCase
    implements UseCase<AddressDetailEntity, SetDefaultAddressParams> {
  final AddressRepository repository;

  const SetDefaultAddressUseCase(this.repository);

  @override
  Future<Either<Failure, AddressDetailEntity>> call(
    SetDefaultAddressParams params,
  ) async {
    return await repository.setDefaultAddress(params.id);
  }
}

class SetDefaultAddressParams extends Equatable {
  final int id;

  const SetDefaultAddressParams({required this.id});

  @override
  List<Object?> get props => [id];
}
