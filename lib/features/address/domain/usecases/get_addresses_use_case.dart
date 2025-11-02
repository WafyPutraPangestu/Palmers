import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/address_entity.dart';
import '../repositories/address_repository.dart';

class GetAddressesUseCase implements UseCase<List<AddressEntity>, NoParams> {
  final AddressRepository repository;

  const GetAddressesUseCase(this.repository);

  @override
  Future<Either<Failure, List<AddressEntity>>> call(NoParams params) async {
    return await repository.getAddresses();
  }
}
