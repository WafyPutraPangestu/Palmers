import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/address_repository.dart';

class DeleteAddressUseCase implements UseCase<bool, DeleteAddressParams> {
  final AddressRepository repository;

  const DeleteAddressUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteAddressParams params) async {
    return await repository.deleteAddress(params.id);
  }
}

class DeleteAddressParams extends Equatable {
  final int id;

  const DeleteAddressParams({required this.id});

  @override
  List<Object?> get props => [id];
}
