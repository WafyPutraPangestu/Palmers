import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/usecase/usecase.dart';
import '../../../../core/errors/failure.dart';
import '../entities/resume_payment_entity.dart';
import '../repositories/order_repository.dart';

class ResumePaymentUseCase
    implements UseCase<ResumePaymentEntity, ResumePaymentParams> {
  final OrderRepository repository;

  ResumePaymentUseCase(this.repository);

  @override
  Future<Either<Failure, ResumePaymentEntity>> call(
    ResumePaymentParams params,
  ) async {
    return await repository.resumePayment(params.orderId);
  }
}

class ResumePaymentParams extends Equatable {
  final int orderId;

  const ResumePaymentParams({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
