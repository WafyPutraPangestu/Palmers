import 'package:palmers/core/errors/app_error.dart';
extension ValidationErrorExtension on ValidationError {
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
  List<String> getErrorFields() {
    return errors?.keys.toList() ?? [];
  }
}