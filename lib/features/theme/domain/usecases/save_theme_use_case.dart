import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/theme/domain/repositories/theme_repository.dart';

class SaveThemeUseCase implements UseCase<void, ThemeMode> {
  final ThemeRepository repository;

  const SaveThemeUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ThemeMode params) async {
    return await repository.saveThemeMode(params);
  }
}
