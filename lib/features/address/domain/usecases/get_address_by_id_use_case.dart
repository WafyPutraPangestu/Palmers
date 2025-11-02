import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/address_detail_entity.dart';
import '../repositories/address_repository.dart';

class GetAddressByIdUseCase
    implements UseCase<AddressDetailEntity, GetAddressByIdParams> {
  final AddressRepository repository;

  const GetAddressByIdUseCase(this.repository);

  @override
  Future<Either<Failure, AddressDetailEntity>> call(
    GetAddressByIdParams params,
  ) async {
    return await repository.getAddressById(params.id);
  }
}

class GetAddressByIdParams extends Equatable {
  final int id;

  const GetAddressByIdParams({required this.id});

  @override
  List<Object?> get props => [id];
}
