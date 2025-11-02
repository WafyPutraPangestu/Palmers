import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/payment_entity.dart';

abstract class PaymentRepository {
  Future<Either<Failure, PaymentStatusEntity>> updatePaymentStatus({
    required int orderId,
    required String transactionStatus,
    Map<String, dynamic>? midtransResult,
  });

  Future<Either<Failure, PaymentStatusEntity>> getPaymentStatus(int orderId);
}
