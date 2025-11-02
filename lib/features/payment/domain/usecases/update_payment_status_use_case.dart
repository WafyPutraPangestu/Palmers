import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/payment_entity.dart';
import '../repositories/payment_repository.dart';

class UpdatePaymentStatusUseCase
    implements UseCase<PaymentStatusEntity, UpdatePaymentStatusParams> {
  final PaymentRepository repository;

  const UpdatePaymentStatusUseCase(this.repository);

  @override
  Future<Either<Failure, PaymentStatusEntity>> call(
    UpdatePaymentStatusParams params,
  ) async {
    return await repository.updatePaymentStatus(
      orderId: params.orderId,
      transactionStatus: params.transactionStatus,
      midtransResult: params.midtransResult,
    );
  }
}

class UpdatePaymentStatusParams extends Equatable {
  final int orderId;
  final String transactionStatus;
  final Map<String, dynamic>? midtransResult;

  const UpdatePaymentStatusParams({
    required this.orderId,
    required this.transactionStatus,
    this.midtransResult,
  });

  @override
  List<Object?> get props => [orderId, transactionStatus, midtransResult];
}
