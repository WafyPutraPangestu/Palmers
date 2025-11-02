import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/checkout_entity.dart';

abstract class CheckoutRepository {
  Future<Either<Failure, ShippingEntity>> calculateShipping(int addressId);

  Future<Either<Failure, CheckoutResultEntity>> processCheckout({
    required List<int> selectedItemIds,
    required int addressId,
  });

  Future<Either<Failure, CheckoutSummaryEntity>> getCheckoutSummary(
    List<int> selectedItemIds,
  );
}
