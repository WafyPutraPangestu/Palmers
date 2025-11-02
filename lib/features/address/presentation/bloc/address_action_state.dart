import 'package:equatable/equatable.dart';

abstract class AddressActionState extends Equatable {
  const AddressActionState();

  @override
  List<Object?> get props => [];
}

class AddressActionInitialState extends AddressActionState {}

class AddressActionLoadingState extends AddressActionState {
  final AddressActionType type;

  const AddressActionLoadingState({required this.type});

  @override
  List<Object?> get props => [type];
}

class AddressActionSuccessState extends AddressActionState {
  final String message;
  final AddressActionType actionType;
  final dynamic data;

  const AddressActionSuccessState({
    required this.message,
    required this.actionType,
    this.data,
  });

  @override
  List<Object?> get props => [message, actionType, data];
}

class AddressActionErrorState extends AddressActionState {
  final String message;
  final AddressActionType actionType;

  const AddressActionErrorState(this.message, {required this.actionType});

  @override
  List<Object?> get props => [message, actionType];
}

class AddressActionValidationErrorState extends AddressActionState {
  final String message;
  final Map<String, List<String>>? errors;
  final AddressActionType actionType;

  const AddressActionValidationErrorState(
    this.message, {
    this.errors,
    required this.actionType,
  });

  String? getFieldError(String fieldName) {
    if (errors == null) return null;
    final fieldErrors = errors![fieldName];
    return fieldErrors != null && fieldErrors.isNotEmpty
        ? fieldErrors.first
        : null;
  }

  bool hasFieldError(String fieldName) {
    return errors != null &&
        errors!.containsKey(fieldName) &&
        errors![fieldName]!.isNotEmpty;
  }

  @override
  List<Object?> get props => [message, errors, actionType];
}

enum AddressActionType { create, update, delete, setDefault }
