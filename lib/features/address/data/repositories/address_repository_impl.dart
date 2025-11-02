import 'package:dartz/dartz.dart';
import 'package:palmers/core/utils/app_logger.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/entities/address_detail_entity.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_data_source.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDataSource remoteDataSource;

  const AddressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses() async {
    try {
      final result = await remoteDataSource.getAddresses();

      if (result.success && result.data != null) {
        final entities = result.data!.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Get addresses validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Get addresses error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Get addresses unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil data alamat'));
    }
  }

  @override
  Future<Either<Failure, AddressDetailEntity>> getAddressById(int id) async {
    try {
      final result = await remoteDataSource.getAddressById(id);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Get address by id validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Get address by id error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Get address by id unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil detail alamat'));
    }
  }

  @override
  Future<Either<Failure, AddressDetailEntity>> createAddress(
    Map<String, dynamic> addressData,
  ) async {
    try {
      final result = await remoteDataSource.createAddress(addressData);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Create address validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Create address error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Create address unexpected error: $e');
      return Left(ServerFailure('Gagal menambahkan alamat'));
    }
  }

  @override
  Future<Either<Failure, AddressDetailEntity>> updateAddress(
    int id,
    Map<String, dynamic> addressData,
  ) async {
    try {
      final result = await remoteDataSource.updateAddress(id, addressData);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Update address validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Update address error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Update address unexpected error: $e');
      return Left(ServerFailure('Gagal memperbarui alamat'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAddress(int id) async {
    try {
      final result = await remoteDataSource.deleteAddress(id);

      if (result.success) {
        return const Right(true);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Delete address validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Delete address error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Delete address unexpected error: $e');
      return Left(ServerFailure('Gagal menghapus alamat'));
    }
  }

  @override
  Future<Either<Failure, AddressDetailEntity>> setDefaultAddress(int id) async {
    try {
      final result = await remoteDataSource.setDefaultAddress(id);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Set default address validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Set default address error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Set default address unexpected error: $e');
      return Left(ServerFailure('Gagal mengatur alamat default'));
    }
  }
}
