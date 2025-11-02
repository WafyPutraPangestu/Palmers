import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class ClearCartUseCase implements UseCase<CartSummaryEntity, NoParams> {
  final CartRepository repository;

  const ClearCartUseCase(this.repository);

  @override
  Future<Either<Failure, CartSummaryEntity>> call(NoParams params) async {
    return await repository.clearCart();
  }
}
