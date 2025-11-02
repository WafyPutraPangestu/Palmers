import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class ThemeState extends Equatable {
  const ThemeState();

  @override
  List<Object> get props => [];
}

class ThemeInitialState extends ThemeState {}

class ThemeLoadingState extends ThemeState {}

class ThemeLoadedState extends ThemeState {
  final ThemeMode themeMode;

  const ThemeLoadedState(this.themeMode);

  @override
  List<Object> get props => [themeMode];
}

class ThemeErrorState extends ThemeState {
  final String message;

  const ThemeErrorState(this.message);
  @override
  List<Object> get props => [message];
}

class ThemeChangeState extends ThemeState {
  final ThemeMode themeMode;

  const ThemeChangeState(this.themeMode);

  @override
  List<Object> get props => [themeMode];
}
