import 'package:equatable/equatable.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';

abstract class CategoryUpsertState extends Equatable {
  const CategoryUpsertState();

  @override
  List<Object?> get props => [];
}

class CategoryUpsertInitialState extends CategoryUpsertState {}

class CategoryUpsertLoadingState extends CategoryUpsertState {
  final CategoryUpsertStateType type;

  const CategoryUpsertLoadingState({
    this.type = CategoryUpsertStateType.create,
  });

  @override
  List<Object?> get props => [type];
}

class CategoryUpsertSuccessState extends CategoryUpsertState {
  final String message;
  final CategoryUpsertActionType actionType;
  final CategoryDetailEntity category;

  const CategoryUpsertSuccessState({
    required this.message,
    required this.actionType,
    required this.category,
  });

  @override
  List<Object?> get props => [message, actionType, category];
}

class CategoryUpsertErrorState extends CategoryUpsertState {
  final String message;
  final CategoryUpsertStateType errorType;

  const CategoryUpsertErrorState(
    this.message, {
    this.errorType = CategoryUpsertStateType.create,
  });

  @override
  List<Object?> get props => [message, errorType];
}

// Tambahan state untuk validation error
class CategoryUpsertValidationErrorState extends CategoryUpsertState {
  final String message;
  final Map<String, List<String>>? errors;
  final CategoryUpsertStateType type;

  const CategoryUpsertValidationErrorState(
    this.message, {
    this.errors,
    this.type = CategoryUpsertStateType.create,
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

enum CategoryUpsertStateType { create, update }

enum CategoryUpsertActionType { create, update }
