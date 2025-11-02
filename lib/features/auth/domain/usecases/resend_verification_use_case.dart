import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/auth/domain/repositories/auth_repository.dart';

class ResendVerificationUseCase implements UseCase<void, NoParams> {
  final AuthRepository repository;

  const ResendVerificationUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.resendVerification();
  }
}
