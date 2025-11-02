import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

abstract class AdminProductUpsertState extends Equatable {
  const AdminProductUpsertState();

  @override
  List<Object?> get props => [];
}

class AdminProductUpsertInitialState extends AdminProductUpsertState {}

class AdminProductUpsertLoadingState extends AdminProductUpsertState {
  final AdminProductUpsertStateType type;

  const AdminProductUpsertLoadingState({
    this.type = AdminProductUpsertStateType.create,
  });

  @override
  List<Object?> get props => [type];
}

class AdminProductUpsertSuccessState extends AdminProductUpsertState {
  final String message;
  final AdminProductUpsertActionType actionType;
  final ProductDetailEntity product;

  const AdminProductUpsertSuccessState({
    required this.message,
    required this.actionType,
    required this.product,
  });

  @override
  List<Object?> get props => [message, actionType, product];
}

class AdminProductUpsertErrorState extends AdminProductUpsertState {
  final String message;
  final AdminProductUpsertStateType errorType;

  const AdminProductUpsertErrorState(
    this.message, {
    this.errorType = AdminProductUpsertStateType.create,
  });

  @override
  List<Object?> get props => [message, errorType];
}

// State baru untuk validation error
class AdminProductUpsertValidationErrorState extends AdminProductUpsertState {
  final String message;
  final Map<String, List<String>>? errors;
  final AdminProductUpsertStateType type;

  const AdminProductUpsertValidationErrorState(
    this.message, {
    this.errors,
    this.type = AdminProductUpsertStateType.create,
  });

  String? getFieldError(String fieldName) {
    if (errors == null) return null;
    final fieldErrors = errors![fieldName];
    return fieldErrors != null && fieldErrors.isNotEmpty
        ? fieldErrors.first
        : null;
  }

  String getAllErrorsAsString() {
    if (errors == null || errors!.isEmpty) return message;

    final List<String> allErrors = [];

    errors!.forEach((field, fieldErrors) {
      for (String error in fieldErrors) {
        allErrors.add('• $error');
      }
    });

    return allErrors.join('\n');
  }

  bool hasFieldError(String fieldName) {
    return errors != null &&
        errors!.containsKey(fieldName) &&
        errors![fieldName]!.isNotEmpty;
  }

  @override
  List<Object?> get props => [message, errors, type];
}

enum AdminProductUpsertStateType { create, update }

enum AdminProductUpsertActionType { create, update }
