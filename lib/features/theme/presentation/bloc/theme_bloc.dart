import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/presentation/bloc/theme_event.dart';
import 'package:palmers/features/presentation/bloc/theme_state.dart';
import 'package:palmers/features/theme/domain/usecases/get_theme_use_case.dart';
import 'package:palmers/features/theme/domain/usecases/save_theme_use_case.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final GetThemeUseCase getThemeUseCase;
  final SaveThemeUseCase saveThemeUseCase;

  ThemeBloc({required this.getThemeUseCase, required this.saveThemeUseCase})
    : super(ThemeInitialState()) {
    on<LoadThemeEvent>(_onLoadTheme);
    on<ChangeThemeEvent>(_onChangeTheme);
  }

  Future<void> _onLoadTheme(
    LoadThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    final result = await getThemeUseCase(NoParams());
    result.fold(
      (failure) => emit(const ThemeLoadedState(ThemeMode.system)),
      (themeMode) => emit(ThemeLoadedState(themeMode)),
    );
  }

  Future<void> _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    await saveThemeUseCase(event.themeMode);

    emit(ThemeLoadedState(event.themeMode));
  }
}
