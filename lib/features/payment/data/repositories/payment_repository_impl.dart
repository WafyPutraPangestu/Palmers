import 'package:dartz/dartz.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource remoteDataSource;

  const PaymentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PaymentStatusEntity>> updatePaymentStatus({
    required int orderId,
    required String transactionStatus,
    Map<String, dynamic>? midtransResult,
  }) async {
    try {
      final result = await remoteDataSource.updatePaymentStatus(
        orderId: orderId,
        transactionStatus: transactionStatus,
        midtransResult: midtransResult,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();

        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Gagal memperbarui status pembayaran'));
    }
  }

  @override
  Future<Either<Failure, PaymentStatusEntity>> getPaymentStatus(
    int orderId,
  ) async {
    try {
      final result = await remoteDataSource.getPaymentStatus(orderId);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();

        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Gagal mendapatkan status pembayaran'));
    }
  }
}
