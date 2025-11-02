import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/address_detail_entity.dart';
import '../repositories/address_repository.dart';

class CreateAddressUseCase
    implements UseCase<AddressDetailEntity, CreateAddressParams> {
  final AddressRepository repository;

  const CreateAddressUseCase(this.repository);

  @override
  Future<Either<Failure, AddressDetailEntity>> call(
    CreateAddressParams params,
  ) async {
    return await repository.createAddress(params.addressData);
  }
}

class CreateAddressParams extends Equatable {
  final Map<String, dynamic> addressData;

  const CreateAddressParams({required this.addressData});

  @override
  List<Object?> get props => [addressData];
}
