import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;

  const ValidationFailure(super.message, {this.errors});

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
  List<Object?> get props => [message, errors];
}
