import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/address_detail_entity.dart';
import '../repositories/address_repository.dart';

class UpdateAddressUseCase
    implements UseCase<AddressDetailEntity, UpdateAddressParams> {
  final AddressRepository repository;

  const UpdateAddressUseCase(this.repository);

  @override
  Future<Either<Failure, AddressDetailEntity>> call(
    UpdateAddressParams params,
  ) async {
    return await repository.updateAddress(params.id, params.addressData);
  }
}

class UpdateAddressParams extends Equatable {
  final int id;
  final Map<String, dynamic> addressData;

  const UpdateAddressParams({required this.id, required this.addressData});

  @override
  List<Object?> get props => [id, addressData];
}
