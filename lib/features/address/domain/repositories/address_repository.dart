import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/address_entity.dart';
import '../entities/address_detail_entity.dart';

abstract class AddressRepository {
  Future<Either<Failure, List<AddressEntity>>> getAddresses();

  Future<Either<Failure, AddressDetailEntity>> getAddressById(int id);

  Future<Either<Failure, AddressDetailEntity>> createAddress(
    Map<String, dynamic> addressData,
  );

  Future<Either<Failure, AddressDetailEntity>> updateAddress(
    int id,
    Map<String, dynamic> addressData,
  );

  Future<Either<Failure, bool>> deleteAddress(int id);

  Future<Either<Failure, AddressDetailEntity>> setDefaultAddress(int id);
}
