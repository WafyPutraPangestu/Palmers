import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/errors/failure.dart';

abstract class ThemeRepository {
  Future<Either<Failure, ThemeMode>> getThemeMode();
  Future<Either<Failure, void>> saveThemeMode(ThemeMode mode);
}
