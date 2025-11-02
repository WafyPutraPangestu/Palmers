import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/theme/data/datasources/theme_local_data_source.dart';
import 'package:palmers/features/theme/domain/repositories/theme_repository.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  final ThemeLocalDataSource localDataSource;

  const ThemeRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, ThemeMode>> getThemeMode() async {
    try {
      final themeName = await localDataSource.getTheme();
      final themeMode = ThemeMode.values.firstWhere(
        (e) => e.name == themeName,
        orElse: () => ThemeMode.system,
      );
      return Right(themeMode);
    } catch (e) {
      return Left(CacheFailure("Gagal memuat tema"));
    }
  }

  @override
  Future<Either<Failure, void>> saveThemeMode(ThemeMode mode) async {
    try {
      await localDataSource.saveTheme(mode.name);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure("Gagal menyimpan tema"));
    }
  }
}
