import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/theme/domain/repositories/theme_repository.dart';

class GetThemeUseCase implements UseCase<ThemeMode, NoParams> {
  final ThemeRepository repository;

  const GetThemeUseCase(this.repository);

  @override
  Future<Either<Failure, ThemeMode>> call(NoParams params) async {
    return await repository.getThemeMode();
  }
}
